class TimeLight {
  float intensity;
  float fade;

  TimeLight() {
    update();
  }

  void update() {
    float h = hour() + minute() / 60.0;
    
    // Mais intenso durante a noite
    float v = 1.0 - (0.5 * cos(TWO_PI * (h - 3) / 24.0) + 0.5);
    intensity = map(v, 0, 1, 0.35, 1.15);

    // Quanto mais intenso, mais longo é o rasto
    fade = map(intensity, 0.35, 1.15, 30, 14);
  }
}
