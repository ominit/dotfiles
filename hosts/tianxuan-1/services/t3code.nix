_: {
  config = {
    modules.t3code = {
      enable = true;
      port = 10001;
      links = {
        mayohiga = 20000;
        makai = 20001;
      };
    };
  };
}
