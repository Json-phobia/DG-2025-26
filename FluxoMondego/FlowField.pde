class FlowField {
  float noiseScale = 0.01;

  FlowField() {
  }

  float getAngle(float x, float y, float offset) {
    float n = noise(
      x * noiseScale,
      y * 0.08 + offset,
      time
    );

    // Ângulo pequeno para o movimento ser horizontal
    float angle = map(n, 0, 1, -PI * 0.16, PI * 0.16);

    return angle;
  }
}
