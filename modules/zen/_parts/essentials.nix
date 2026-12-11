{containers, ...}: {
  pins = {
    "YouTube" = {
      container = containers.Personal.id;
      url = "https://youtube.com";
      isEssential = true;
      position = 101;
    };
    "Proton" = {
      container = containers.Personal.id;
      url = "https://mail.proton.me";
      isEssential = true;
      position = 102;
    };
    "Home Assistant" = {
      container = containers.Personal.id;
      url = "https://home-assistant.hla1.jhofer.org/home/overview";
      isEssential = true;
      position = 103;
    };
    "Karma" = {
      container = containers.Personal.id;
      url = "https://karma.hla1.jhofer.lan";
      isEssential = true;
      position = 104;
    };
    "Matrix" = {
      url = "https://app.element.io";
      container = containers.Personal.id;
      isEssential = true;
      position = 105;
    };
    "AI" = {
      url = "https://ai.jhofer.org/";
      container = containers.Personal.id;
      isEssential = true;
      position = 106;
    };
  };
}
