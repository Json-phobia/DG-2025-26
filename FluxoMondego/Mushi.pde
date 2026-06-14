class Mushi {
  float x;
  float y;

  float oldX;
  float oldY;

  float speed;
  float life;
  float maxLife;

  float size;
  float glowSize;

  float offset;
  float pulseSpeed;

  boolean bigMushi;

  Mushi() {
    reset();
    x = random(width);
    oldX = x;
  }

  void reset() {
    x = -random(20, 100);
    y = random(height);

    oldX = x;
    oldY = y;

    speed = random(0.25, 1.1);

    maxLife = random(220, 700);
    life = maxLife;

    // A maioria é pequena, alguns são maiores
    bigMushi = random(1) < 0.08;

    if (bigMushi) {
      size = random(1.8, 3.2);
      glowSize = random(4, 7);
      speed *= 0.75;
    } else {
      size = random(0.8, 1.7);
      glowSize = random(2.5, 4.5);
    }

    offset = random(1000);
    pulseSpeed = random(0.01, 0.035);
  }

  void update() {
    oldX = x;
    oldY = y;

    // Campo de fluxo horizontal
    float angle = flow.getAngle(x, y, offset);

    x += cos(angle) * speed * light.intensity;
    y += sin(angle) * speed * 0.45;

    // Movimento vivo, tipo organismo
    float wiggle = sin(frameCount * pulseSpeed + offset) * 0.18;
    y += wiggle;

    // Pequena flutuação aleatória suave
    y += map(noise(offset, time), 0, 1, -0.12, 0.12);

    y = constrain(y, 0, height - 1);

    life -= 0.5;

    if (x > width + 15 || life <= 0) {
      reset();
    }
  }

  void display() {
    float lifeAmount = life / maxLife;

    // Pulso de brilho
    float pulse = noise(offset, frameCount * 0.02);

    float alpha = map(lifeAmount, 0, 1, 0, 160);
    alpha *= light.intensity;
    alpha *= map(pulse, 0, 1, 0.7, 1.4);

    float humidityGlow = map(weather.humidity, 30, 100, 0.8, 1.3);
    alpha *= humidityGlow;

    // Cores tipo Mushi mudam consoante a hora mas não chegam a 0
    float r = map(hour(), 0, 24, 55, 255);
    float g = map(minute(), 0, 60, 55, 255);
    float b = map(second(), 0, 60, 55, 255);

    // Rasto luminoso
    stroke(r, g, b, alpha * 0.6);
    strokeWeight(size);
    line(oldX, oldY, x, y);

    // Aura exterior
    noStroke();
    fill(r, g, b, alpha * 0.12);
    ellipse(x, y, glowSize, glowSize * 0.7);

    // Corpo do mushi
    fill(r, g, b, alpha);
    ellipse(x, y, size, size);

    // Núcleo branco/amarelado
    fill(240, 255, 180, alpha * 0.8);
    ellipse(x, y, size * 0.45, size * 0.45);

    // Alguns mushis grandes deixam faíscas
    if (bigMushi && random(1) > 0.97) {
      stroke(230, 255, 160, alpha * 0.7);
      strokeWeight(1);
      point(x - random(1, 5), y + random(-1, 1));
    }
  }
}
