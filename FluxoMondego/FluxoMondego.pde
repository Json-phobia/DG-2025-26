// Fluxo do Mondego - DG TP2 
// Miguel Teixeira uc2022208453
// Carolina Barreiros uc2025163255
// Partículas como Mushis
// Ecrã: 350x24 pixels

import java.net.*;
import java.io.*;

Tx tx;

int NUM_MUSHIS = 650;

ArrayList<Mushi> mushis;
FlowField flow;
TimeLight light;
WeatherData weather;

float time = 0;

void setup() {
  size(350, 24);
  noSmooth();
  frameRate(60);

  mushis = new ArrayList<Mushi>();
  flow = new FlowField();
  light = new TimeLight();
  weather = new WeatherData();

  weather.loadWeather();

  for (int i = 0; i < NUM_MUSHIS; i++) {
    mushis.add(new Mushi());
  }

  background(0);

  // Liga ao visualizador 3D
  tx = new Tx(this, "127.0.0.1", 5005, width, height);
  tx.start();
}

void draw() {
  time += 0.01;

  light.update();
  weather.update();

  // Ajusta quantidade de mushis pela humidade
  updateMushiAmount();

  // Fundo com fade para deixar rasto
  noStroke();
  fill(0, light.fade);
  rect(0, 0, width, height);

  // Correntes suaves do rio
  drawRiverLines();

  // Desenha os mushis com mistura aditiva
  blendMode(ADD);


  for (Mushi m : mushis) {
    m.update();
    m.display();
  }

  if (tx != null) {
    tx.send(get());
  }

  blendMode(BLEND);

  // Envia uma vez por frame para o 3D
  if (tx != null) {
    tx.send(get());
  }
}

void updateMushiAmount() {
  int target = weather.targetMushis;

  // Se houver poucos mushis, adiciona alguns
  if (mushis.size() < target) {
    int amountToAdd = min(3, target - mushis.size());

    for (int i = 0; i < amountToAdd; i++) {
      mushis.add(new Mushi());
    }
  }

  // Se houver demasiados, remove alguns
  if (mushis.size() > target) {
    int amountToRemove = min(3, mushis.size() - target);

    for (int i = 0; i < amountToRemove; i++) {
      mushis.remove(mushis.size() - 1);
    }
  }
}

void drawRiverLines() {
  noFill();

  for (int i = 0; i < 4; i++) {
    float baseY = map(i, 0, 3, 4, height - 4);

    stroke(20, 90, 100, 16 * light.intensity);
    strokeWeight(1);

    beginShape();

    for (int x = 0; x < width; x += 8) {
      float n = noise(x * 0.02, i * 0.4, time * 0.2);
      float y = baseY + map(n, 0, 1, -3, 3);

      vertex(x, y);
    }

    endShape();
  }
}

void stop() {
  if (tx != null) {
    tx.stop();
  }

  super.stop();
}
