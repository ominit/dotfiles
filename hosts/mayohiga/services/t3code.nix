_: {
  config = {
    modules.t3code = {
      enable = true;
      port = 10003;
      links = {
        tianxuan-1 = 20000;
        makai = 20001;
      };
    };
  };
}
