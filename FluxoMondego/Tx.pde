class Tx {
  PApplet parent;

  String host;
  int port;

  int streamW;
  int streamH;

  Socket socket;
  DataOutputStream out;

  boolean running = true;
  boolean connected = false;

  Tx(PApplet parent, String host, int port, int streamW, int streamH) {
    this.parent = parent;
    this.host = host;
    this.port = port;
    this.streamW = streamW;
    this.streamH = streamH;
  }

  void start() {
    Thread t = new Thread(new Runnable() {
      public void run() {
        while (running) {
          if (!connected) {
            connect();
          }

          try {
            Thread.sleep(1000);
          }
          catch (Exception e) {
          }
        }
      }
    });

    t.start();
  }

  void connect() {
    try {
      socket = new Socket(host, port);
      socket.setTcpNoDelay(true);

      out = new DataOutputStream(new BufferedOutputStream(socket.getOutputStream()));
      DataInputStream in = new DataInputStream(new BufferedInputStream(socket.getInputStream()));

      // Mensagem esperada pelo RX do professor
      out.writeUTF("RGB_STREAM_V1");
      out.writeInt(streamW);
      out.writeInt(streamH);
      out.flush();

      int accepted = in.readByte();

      if (accepted == 1) {
        connected = true;
        println("Ligado ao RX 3D");
      } else {
        println("Ligação recusada");
        closeConnection();
      }
    }
    catch (Exception e) {
      connected = false;
      closeConnection();
    }
  }

  void send(PImage img) {
    if (!connected || out == null) {
      return;
    }

    try {
      img.loadPixels();

      int frameSize = streamW * streamH * 3;
      byte[] bytes = new byte[frameSize];

      int index = 0;

      for (int i = 0; i < streamW * streamH; i++) {
        color c = img.pixels[i];

        bytes[index++] = (byte) red(c);
        bytes[index++] = (byte) green(c);
        bytes[index++] = (byte) blue(c);
      }

      out.writeInt(frameSize);
      out.write(bytes);
      out.flush();
    }
    catch (Exception e) {
      println("Ligação perdida");
      connected = false;
      closeConnection();
    }
  }

  void closeConnection() {
    try {
      if (out != null) out.close();
    }
    catch (Exception e) {
    }

    try {
      if (socket != null) socket.close();
    }
    catch (Exception e) {
    }

    out = null;
    socket = null;
  }

  void stop() {
    running = false;
    closeConnection();
  }
}
