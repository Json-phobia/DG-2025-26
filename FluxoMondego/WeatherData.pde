class WeatherData {
  float humidity = 70; // valor inicial caso a API falhe
  int targetMushis = 650;

  int minMushis = 300;
  int maxMushis = 1000;

  int lastUpdate = 0;
  int updateInterval = 10 * 60 * 1000; // 10 minutos

  WeatherData() {
  }

  void update() {
    // Só vai buscar dados de 10 em 10 minutos
    if (millis() - lastUpdate > updateInterval || lastUpdate == 0) {
      loadWeather();
      lastUpdate = millis();
    }
  }

  void loadWeather() {
    try {
      String url = "https://api.open-meteo.com/v1/forecast" 
        + "?latitude=40.20564"
        + "&longitude=-8.41955"
        + "&current=relative_humidity_2m"
        + "&timezone=Europe%2FLisbon";

      JSONObject json = loadJSONObject(url);

      JSONObject current = json.getJSONObject("current");

      humidity = current.getFloat("relative_humidity_2m");

      targetMushis = int(map(humidity, 30, 100, minMushis, maxMushis));
      targetMushis = constrain(targetMushis, minMushis, maxMushis);

      println("Humidade em Coimbra: " + humidity + "%");
      println("Número de mushis: " + targetMushis);
    }
    catch (Exception e) {
      println("Erro ao carregar meteorologia. A usar valor anterior.");
    }
  }
}
