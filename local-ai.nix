{ pkgs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    environmentVariables = {
      OLLAMA_KEEP_ALIVE = "5m";
    };
  };

  services.searx = {
    enable = true;
    settings = {
      server = {
        port = 8080;
        bind_address = "127.0.0.1";
        secret_key = "local_only_change_if_exposed";
      };
      search = {
        formats = [ "html" "json" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    opencode
    nodejs
  ];
}
