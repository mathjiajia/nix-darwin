{
  programs.yazi.settings = {
    mgr = {
      linemode = "mtime";
      sort_by = "natural";
    };
    preview = {
      max_height = 1800;
      max_width = 1200;
    };

    plugin.prepend_fetchers = [
      {
        url = "*";
        run = "git";
        group = "git";
      }
      {
        url = "*/";
        run = "git";
        group = "git";
      }
    ];

  };
}
