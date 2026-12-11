{
  containers,
  zen,
  ...
}: let
  spaces = {
    "Personal" = {
      icon = "chrome://browser/skin/zen-icons/selectable/planet.svg";
      container = containers."Personal".id;
      position = 1000;
      theme = {
        type = "gradient";
        colors = [
          {
            red = 183;
            green = 189;
            blue = 248;
            algorithm = "floating";
            type = "explicit-lightness";
          }
        ];
        opacity = 0.8;
        texture = 0.1;
      };
    };
  };

  pins = {
    "Paper" = {
      url = "https://paper.jhofer.lan";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      position = 200;
    };
    "Trakt" = {
      url = "https://app.trakt.tv/home";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      position = 201;
    };
    "Reddit" = {
      url = "https://www.reddit.com/";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      position = 202;
    };
    "Mastodon" = {
      url = "https://mastodon.de/home";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      position = 203;
    };
    "Chaos Social" = {
      url = "https://chaos.social/home";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      position = 204;
    };

    # --- START Trivia folder ---
    "Trivia" = {
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      isGroup = true;
      isFolderCollapsed = true;
      position = 205;
    };
    "JetPunk" = {
      url = "https://www.jetpunk.com/";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      folderParentId = zen.pins."Trivia".id;
      position = 206;
    };
    "WikiTrivia" = {
      url = "https://wikitrivia.tomjwatson.com/";
      container = containers.Personal.id;
      workspace = zen.spaces."Personal".id;
      folderParentId = zen.pins."Trivia".id;
      position = 207;
    };
    # --- END Trivia folder ---
  };

  joinedTabs = {
    "Mastodon + Chaos Social" = {
      id = "mastodon-chaos-social-split";
      gridType = "vsep";
      tabs = [
        zen.pins."Mastodon".id
        zen.pins."Chaos Social".id
      ];
    };
  };
in {inherit spaces pins joinedTabs;}
