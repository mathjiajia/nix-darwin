#!/usr/bin/env python3
"""Write types.lua from types.lua.in and the API that the running Rex server describes.

Run it after updating Rex, with the Rex app open: ./generate-types.py
"""

import json
import re
import subprocess
import urllib.request
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
IOS_ACTIONS = "https://www.superlogical.com/rex/docs/reference/ios-actions.md"
CREATOR = "com.superlogical."
CLOSE_IDS = {"session_id", "block_id", "window_id"}
CREATOR_LABELS = {
    "terminal": "Terminal",
    "fs": "File browser and filesystem",
    "viewer": "Viewer",
    "audio": "Audio",
    "onboarding": "Onboarding",
    "tunnel": "Tunnel",
}
FLAVOR_OPTIONS = {
    CREATOR + "terminal.shell": "rex.TerminalOptions",
    CREATOR + "fs.browser": "rex.FsBrowserOptions",
    CREATOR + "viewer.file": "rex.ViewerOptions",
}
# These comments say something the API's descriptions leave out.
KEEP_COMMENT = {("rex.Shortcut", "keys"), ("rex.session.SetLayerStateArgs", "state")}


def rex(*args):
    return json.loads(
        subprocess.run(
            ["rex", *args], check=True, capture_output=True, text=True
        ).stdout
    )


def pascal(name):
    return "".join(word[:1].upper() + word[1:] for word in re.split(r"[_.\-]", name))


def snake(name):
    return re.sub(r"(?<!^)([A-Z])", r"_\1", name).lower()


def one_line(text):
    return re.sub(r"\s+", " ", text or "").strip()


def short(creator):
    return creator.removeprefix(CREATOR)


def properties(schema):
    return (schema or {}).get("properties") or {}


def required(schema):
    return (schema or {}).get("required") or []


def schema_types(schema):
    kinds = schema.get("type") or []
    return [
        kind
        for kind in ([kinds] if isinstance(kinds, str) else kinds)
        if kind != "null"
    ]


def shape(schema):
    """A key that is equal for schemas that differ only in their descriptions."""
    schema = schema or {}
    if fields := properties(schema):
        return tuple(
            (name, name in required(schema), shape(field))
            for name, field in sorted(fields.items())
        )
    nested = [
        shape(schema[key])
        for key in ("items", "additionalProperties")
        if isinstance(schema.get(key), dict)
    ]
    return (*schema_types(schema), *(schema.get("enum") or []), *nested)


def walk(text, start=0):
    """Yield (index, character) for the characters outside brackets and quotes."""
    depth, quote = 0, None
    for i in range(start, len(text)):
        char = text[i]
        if quote:
            quote = None if char == quote else quote
            continue
        if depth == 0:
            yield i, char
        if char in "\"'":
            quote = char
        elif char in "({[<":
            depth += 1
        elif char in ")}]>":
            depth -= 1


def split_type(text):
    """Split the text after a field's name into its type and its comment."""
    text = re.sub(r"([})])\s+\[\]", r"\1[]", text)
    for i, char in walk(text):
        rest = text[i:].lstrip()
        if (
            char.isspace()
            and rest
            and not rest.startswith("|")
            and text[:i].rstrip()[-1] not in "|:,"
        ):
            return text[:i], rest
    return text, ""


def split_commas(text):
    commas = [i for i, char in walk(text) if char == ","]
    return [
        text[a + 1 : b].strip() for a, b in zip([-1, *commas], [*commas, len(text)])
    ]


class Field:
    def __init__(self, name, optional, type, comment=""):
        self.name, self.optional, self.type, self.comment = (
            name,
            optional,
            type,
            comment,
        )
        self.docs = []


class Class:
    def __init__(self, name, parents=(), before=()):
        self.name, self.parents, self.before = name, list(parents), list(before)
        self.fields, self.tags, self.schemas = {}, [], []

    def add(self, name, optional, type, comment=""):
        self.fields[name] = Field(name, optional, type, comment)
        return self.fields[name]

    def __str__(self):
        parents = ": " + ", ".join(self.parents) if self.parents else ""
        lines = [*self.before, f"---@class {self.name}{parents}", *self.tags]
        fields = self.fields.values()
        documented = any(field.docs for field in fields)
        name_width = max((len(f.name) + f.optional for f in fields), default=0)
        type_width = (
            0
            if documented
            else max((len(f.type) for f in fields if f.comment), default=0)
        )
        for field in fields:
            name = field.name + "?" * field.optional
            text = " ".join(filter(None, [field.comment, *field.docs]))
            lines.append(
                f"---@field {name:{name_width}} {field.type:{type_width}} {text}".rstrip()
            )
        return "\n".join(lines)


def parse_class(paragraph):
    lines = paragraph.split("\n")
    heads = [i for i, line in enumerate(lines) if line.startswith("---@class")]
    if len(heads) != 1 or not all(line.startswith("--") for line in lines):
        return None
    name, _, parents = lines[heads[0]].removeprefix("---@class ").partition(":")
    cls = Class(name.strip(), filter(None, split_commas(parents)), lines[: heads[0]])
    for line in lines[heads[0] + 1 :]:
        if match := re.match(r"---@field\s+(\[\w+\]|\w+)(\??)\s*(.*)$", line):
            cls.add(match[1], bool(match[2]), *split_type(match[3]))
        else:
            cls.tags.append(line)
    return cls


class Types:
    def __init__(self, template):
        self.classes, self.generated, self.by_shape = {}, {}, {}
        self.parts = []
        for paragraph in template.strip("\n").split("\n\n"):
            cls = parse_class(paragraph)
            self.parts.append(cls or paragraph)
            if cls:
                self.classes[cls.name] = cls

    def __getitem__(self, name):
        return self.classes[name]

    def create(self, name, parents=(), before=()):
        if name in self.classes:
            raise SystemExit(
                f"{name} already exists: rename it in types.lua.in or give this schema another name"
            )
        self.classes[name] = self.generated[name] = Class(name, parents, before)
        return self.classes[name]

    def find(self, cls, name):
        if name in cls.fields:
            return cls.fields[name]
        for parent in cls.parents:
            if parent in self.classes and (
                field := self.find(self.classes[parent], name)
            ):
                return field
        return None

    def bind(self, cls, schema, source):
        """Record that schema describes cls, and refine the types of the fields it already has."""
        if any(schema is known for known, _ in cls.schemas):
            return
        cls.schemas.append((schema, source))
        self.remember(cls, schema)
        for name, field_schema in properties(schema).items():
            if field := self.find(cls, name):
                field.type = self.refine(
                    field.type, field_schema, cls.name + pascal(name), source
                )

    def remember(self, cls, schema):
        if len(properties(schema)) >= 3:
            self.by_shape.setdefault(shape(schema), cls.name)

    def refine(self, type, schema, name, source):
        """Keep a type from the template, and replace only the parts that say less than the schema."""
        schema = schema or {}
        optional = "?" * type.endswith("?")
        base = type.removesuffix("?")
        if base.endswith("[]") and not base.startswith(("fun", "(")):
            return (
                self.refine(base[:-2], schema.get("items"), name, source)
                + "[]"
                + optional
            )
        values = schema.get("additionalProperties")
        if (match := re.match(r"table<string,\s*(.*)>$", base)) and isinstance(
            values, dict
        ):
            return f"table<string, {self.refine(match[1], values, name, source)}>{optional}"
        if base in self.classes:
            self.bind(self.classes[base], schema, source)
            return type
        if (
            base.startswith("{")
            and split_type(base)[1] == ""
            and base.endswith("}")
            and properties(schema)
        ):
            cls = self.create(name)
            for entry in filter(None, split_commas(base[1:-1])):
                key, _, field_type = entry.partition(":")
                cls.add(
                    key.strip().rstrip("?"),
                    key.strip().endswith("?"),
                    field_type.strip(),
                )
            self.bind(cls, schema, source)
            return name + optional
        if base == "table" or (base == "any" and properties(schema)):
            return self.build(schema, name, source) + optional
        if base == "string" and schema.get("enum"):
            literals = " | ".join(map(json.dumps, schema["enum"]))
            return f"({literals})?" if optional else literals
        return type

    def build(self, schema, name, source):
        schema = schema or {}
        if options := schema.get("anyOf"):
            return " | ".join(
                self.build(option, f"{name}{i}", source)
                for i, option in enumerate(options, 1)
            )
        if "$ref" in schema:
            return "table"
        if schema.get("enum"):
            return " | ".join(map(json.dumps, schema["enum"]))
        kinds = schema_types(schema)
        if len(kinds) > 1:
            return " | ".join(
                self.build({**schema, "type": kind}, name, source) for kind in kinds
            )
        kind = kinds[0] if kinds else "any"
        if kind == "array":
            item = self.build(schema.get("items"), name + "Item", source)
            return f"({item})[]" if " | " in item else f"{item}[]"
        if kind != "object":
            return kind
        if properties(schema):
            return self.build_class(schema, name, source)
        values = schema.get("additionalProperties")
        return (
            f"table<string, {self.build(values, name + 'Value', source)}>"
            if isinstance(values, dict)
            else "table"
        )

    def build_class(self, schema, name, source):
        if known := self.by_shape.get(shape(schema)):
            self.bind(self.classes[known], schema, source)
            return known
        cls = self.create(name)
        cls.schemas.append((schema, source))
        self.remember(cls, schema)
        self.add_missing_fields(cls, schema, source)
        return name

    def add_missing_fields(self, cls, schema, source):
        for name, field_schema in properties(schema).items():
            if not self.find(cls, name):
                cls.add(
                    name,
                    name not in required(schema),
                    self.build(field_schema, cls.name + pascal(name), source),
                )

    def refine_function(self, field, args_schema, result_schema, name):
        """Refine a method's type. Return its argument type, or None, and its result type."""
        head = re.match(
            r"fun\((?:self: rex\.BlockHandle(?:, )?)?(?:args\??: )?", field.type
        )[0]
        end = next(i for i, char in walk(field.type, len(head)) if char == ")")
        args = field.type[len(head) : end]
        result, *others = split_commas(field.type[end + 1 :].removeprefix(":"))
        if args:
            args = self.refine(args, args_schema, name + "Args", name)
        result = self.refine(result, result_schema, name + "Result", name)
        field.type = f"{head}{args}): {', '.join([result, *others])}"
        return args or None, result

    def describe_fields(self):
        for cls in list(self.classes.values()):
            for schema, source in cls.schemas:
                if all(
                    schema_has_all_new_fields(cls, self, schema, other)
                    for other, _ in cls.schemas
                ):
                    self.add_missing_fields(cls, schema, source)
            for name, field in cls.fields.items():
                if field.docs:
                    continue
                sources = defaultdict(list)
                for schema, source in cls.schemas:
                    if name in properties(schema):
                        sources[
                            one_line(properties(schema)[name].get("description"))
                        ].append(source)
                field.docs = shared_description(sources)
                if field.docs and (cls.name, name) not in KEEP_COMMENT:
                    field.comment = ""

    def render(self):
        generated = sorted(self.generated.values(), key=lambda cls: cls.name.lower())
        return "\n\n".join(map(str, [*self.parts, *generated])) + "\n"


def schema_has_all_new_fields(cls, types, schema, other):
    return all(
        types.find(cls, name) or name in properties(other)
        for name in properties(schema)
    )


def shared_description(sources):
    if not sources:
        return []
    common = max(sources, key=lambda text: len(sources[text]))
    if common and len(sources[common]) * 2 > sum(map(len, sources.values())):
        return [common]
    return [
        f"{', '.join(snake(name.split('.')[-1]) for name in names)}: {text}"
        for text, names in sources.items()
        if text
    ]


def method_docs(method):
    return [
        one_line(method["description"]),
        *map(one_line, method.get("validation_notes") or []),
    ]


def class_docs(method):
    description, *notes = method_docs(method)
    return [
        f"--- {description}",
        *(["---"] if notes else []),
        *(f"--- - {n}" for n in notes),
    ]


def optional_mark(schema):
    return "" if required(schema) else "?"


def add_server_methods(types, methods):
    signatures = {}
    for owner, cls in (
        ("session", types["rex.Session"]),
        ("client", types["rex.Client"]),
    ):
        fallback = cls.fields.pop("[string]")
        for name, method in methods.items():
            prefix, _, key = name.rpartition(".")
            if prefix != owner:
                continue
            args_schema, result_schema = (
                method.get("input_schema"),
                method.get("output_schema"),
            )
            mark = optional_mark(args_schema)
            field = cls.fields.get(key) or cls.add(
                key, False, f"fun(args{mark}: table): table?, string?"
            )
            args, result = types.refine_function(
                field, args_schema, result_schema, f"rex.{owner}.{pascal(key)}"
            )
            field.docs = method_docs(method)
            signatures[name] = (
                "?" if "args?" in field.type else "",
                args or "table",
                result,
            )
        cls.fields["[string]"] = fallback

    call = types["rex.ServerCall"]
    typed = {re.search(r'method: "([^"]+)", ', tag)[1]: tag for tag in call.tags[:-1]}
    overloads = []
    for name, method in methods.items():
        prefix, _, key = name.rpartition(".")
        class_name = f"rex.{prefix}.{pascal(key)}"
        args_schema, result_schema = (
            method.get("input_schema"),
            method.get("output_schema"),
        )
        if name in signatures:
            mark, args, result = signatures[name]
        elif tag := typed.get(name) or typed.get("server." + name):
            field = Field(
                key,
                False,
                re.sub(r'method: "[^"]+", ', "", tag.removeprefix("---@overload ")),
            )
            args, result = types.refine_function(
                field, args_schema, result_schema, class_name
            )
            mark = "?" if "args?" in field.type else ""
        else:
            mark = optional_mark(args_schema)
            args = (
                types.build(args_schema, class_name + "Args", class_name)
                if properties(args_schema)
                else "table"
            )
            result = (
                types.build(result_schema, class_name + "Result", class_name)
                if result_schema
                else "table"
            )
            result += "?"
            if args == class_name + "Args":
                types[args].before = class_docs(method)
        overloads.append(
            f'---@overload fun(method: "{name}", args{mark}: {args}): {result}, string?'
        )
    call.tags = [*overloads, call.tags[-1]]


def add_transfer_schemas(types, creator, key, method):
    stem = f"rex.{short(creator)}.{pascal(key.split('_')[0])}"
    types.bind(types[stem + "Args"], method.get("args_schema") or {}, f"{stem}Begin")
    types.bind(
        types[stem + "Result"], method.get("output_schema") or {}, f"{stem}Begin"
    )


def add_block_methods(types, creators, methods):
    handle = types["rex.BlockHandle"]
    fallback = handle.fields.pop("[string]")
    signatures = {}

    close = methods["block.close"]
    close_schema = close["input_schema"]
    close_options = {
        k: v for k, v in properties(close_schema).items() if k not in CLOSE_IDS
    }
    types.refine_function(
        handle.fields["close"],
        {**close_schema, "properties": close_options},
        close["output_schema"],
        "rex.HandleClose",
    )
    handle.fields["close"].docs = method_docs(close)
    handle.fields["event"].docs = method_docs(methods["block.event"])

    providers = defaultdict(list)
    for creator, creator_methods in creators.items():
        for key, method in creator_methods.items():
            if key != "close":
                providers[key].append((creator, method))
    for key, entries in providers.items():
        class_name = f"rex.{short(entries[0][0])}.{pascal(key)}"
        mark = optional_mark(entries[0][1].get("args_schema"))
        field = handle.fields.get(key) or handle.add(
            key,
            False,
            f"fun(self: rex.BlockHandle, args{mark}: table): table?, string?",
        )
        descriptions = defaultdict(list)
        for creator, method in entries:
            descriptions[one_line(method["description"])].append(
                CREATOR_LABELS.get(short(creator), creator)
            )
            if key in ("download_begin", "upload_begin"):
                add_transfer_schemas(types, creator, key, method)
            else:
                signatures[key] = types.refine_function(
                    field,
                    method.get("args_schema"),
                    method.get("output_schema"),
                    class_name,
                )
        field.comment = ""
        field.docs = [
            f"{', '.join(labels)}: {text}" for text, labels in descriptions.items()
        ]
    handle.fields["[string]"] = fallback

    call = types["rex.BlockCall"]
    typed = {
        (creator, re.search(r'method: "(\w+)"', tag)[1])
        for tag in call.tags[:-1]
        for creator in re.findall(r'"(com\.[\w.]+)"', tag.split(", method:")[0])
    }
    overloads = []
    for creator, creator_methods in creators.items():
        for key, method in creator_methods.items():
            if (creator, key) in typed:
                continue
            mark = optional_mark(method.get("args_schema"))
            args, result = signatures.get(key, (None, "table?"))
            args = (
                call_args(types, args, bool(mark))
                if args and args != "table"
                else "rex.BlockCallArgs"
            )
            overloads.append(
                f'---@overload fun(creator: "{creator}", method: "{key}", args{mark}: {args}): {result}, string?'
            )
    call.tags[-1:] = [*overloads, call.tags[-1]]


def call_args(types, args, optional):
    """Block calls take a method's arguments beside the IDs or inside args."""
    stem = args.removesuffix("Args")
    if stem + "CallArgs" not in types.classes:
        types.create(stem + "CallArgs", ["rex.BlockCallArgs", args])
        types.create(stem + "Call", ["rex.BlockCallArgs"]).add("args", optional, args)
    return f"{stem}CallArgs | {stem}Call"


def add_events(types, creator, events):
    on, wait = types["rex.On"], types["rex.Wait"]
    for event, schema in events.items():
        name = f"rex.{short(creator)}.{pascal(event)}Event"
        if name in types.classes:
            types.bind(types[name], schema, name)
            types[name].before.append(
                f"--- {one_line(schema.get('description'))}".rstrip()
            )
            types.add_missing_fields(types[name], schema, name)
            continue
        cls = types.create(
            name, ["rex.Event"], [f"--- {one_line(schema.get('description'))}".rstrip()]
        )
        cls.schemas.append((schema, name))
        types.add_missing_fields(cls, schema, name)
        event_name = json.dumps(f"{creator}.{event}")
        on.tags.insert(
            -1,
            f"---@overload fun(event: {event_name}, handler: fun(ctx: rex.Context, ev: {name}))",
        )
        wait.tags.insert(
            -1,
            f"---@overload fun(event: {event_name}, filter?: number | table | (fun(ev: {name}, ctx: rex.Context): "
            f'boolean), timeout?: number): {name}?, rex.Context | "timeout"',
        )


def add_flavors(types, creators):
    flavors, options = {}, []
    for creator in creators:
        for flavor in creator["flavors"]:
            full_name, schema = flavor["flavor"], flavor.get("options_schema")
            flavors[full_name] = one_line(flavor["description"])
            if full_name in FLAVOR_OPTIONS:
                types.bind(types[FLAVOR_OPTIONS[full_name]], schema, full_name)
            elif properties(schema):
                parts = dict.fromkeys(
                    [pascal(short(creator["name"])), pascal(flavor["name"])]
                )
                option_type = types.build(
                    schema, f"rex.{''.join(parts)}Options", full_name
                )
                if option_type not in [*options, *FLAVOR_OPTIONS.values()]:
                    options.append(option_type)
    types.parts = [
        part.replace(
            "| @OPTIONS@", "".join(f"| {option} " for option in options).rstrip()
        )
        if isinstance(part, str)
        else part
        for part in types.parts
    ]
    return flavors


def action_text(title, schema):
    names = [name + "?" * (name not in required(schema)) for name in properties(schema)]
    return f"{title} Args: {', '.join(names)}." if names else title


def action_names(creators):
    clients = rex("client", "ls", "--json")["clients"]
    app = next(
        (
            c
            for c in clients
            if (c.get("info") or {}).get("kind") == "app"
            and c["info"]["platform"] == "macos"
        ),
        None,
    )
    if not app:
        raise SystemExit(
            "Open the Rex app on a Mac first: its actions are part of the types"
        )
    actions = {
        action["name"]: action_text(
            f"{action['title'].rstrip('.')}.", action.get("args")
        )
        for action in rex("-C", app["client_id"], "actions", "--json")["actions"]
        if "." in action["name"]
    }
    request = urllib.request.Request(
        IOS_ACTIONS, headers={"User-Agent": "generate-types"}
    )
    with urllib.request.urlopen(request, timeout=20) as response:
        page = response.read().decode()
    for title, name in re.findall(r"</span>([^|\n]+?) \| `([a-z_.]+)`", page):
        actions.setdefault(name, f"{one_line(title)}. iOS only.")
    for creator, methods in creators.items():
        for key, method in methods.items():
            actions[f"{creator}.{key}"] = action_text(
                one_line(method["description"]), method.get("args_schema")
            )
    return actions


def alias_values(values):
    return "\n".join(f'--- | "{name}" {text}' for name, text in values.items())


def main():
    api = rex("api", "call", "help.all", "{}")
    version = rex("api", "call", "server.version", "{}")
    block_types = rex("block", "types", "--json")["creators"]
    methods = {method["name"]: method for method in api["methods"]}
    provided = {
        entry["creator"]: {m["name"]: m for m in entry["methods"]}
        for entry in api["block_types"]
    }
    order = [CREATOR + name for name in CREATOR_LABELS]
    creators = {name: provided[name] for name in [*order, *(provided.keys() - order)]}

    types = Types((HERE / "types.lua.in").read_text())
    add_server_methods(types, methods)
    add_block_methods(types, creators, methods)
    flavors = add_flavors(types, block_types)
    for creator in block_types:
        add_events(types, creator["name"], creator["api"].get("events") or {})
    types.describe_fields()

    text = types.render()
    for token, value in {
        "@VERSION@": f"{version['rex_version']} (API {version['api_revision']})",
        "--- @ACTIONS@": alias_values(action_names(creators)),
        "--- @FLAVORS@": alias_values(flavors),
    }.items():
        text = text.replace(token, value)
    (HERE / "types.lua").write_text(text)
    print(
        f"types.lua: Rex {version['rex_version']}, {len(methods)} server methods, {len(types.generated)} generated classes"
    )


if __name__ == "__main__":
    main()
