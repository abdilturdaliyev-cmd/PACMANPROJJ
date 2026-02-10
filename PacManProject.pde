final int TILE_SIZE = 32;
final int ROWS = 15;
final int COLS = 19;

// 1 = wall, 0 = path
int[][] mapData = {
  {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
  {1,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,1},
  {1,0,1,1,0,1,1,1,0,1,0,1,1,1,0,1,1,0,1},
  {1,0,1,1,0,1,1,1,0,1,0,1,1,1,0,1,1,0,1},
  {1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1},
  {1,0,1,1,0,1,0,1,1,1,1,1,0,1,0,1,1,0,1},
  {1,0,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,0,1},
  {1,1,1,1,0,1,1,1,0,1,0,1,1,1,0,1,1,1,1},
  {1,0,0,0,0,0,0,1,0,0,0,1,0,0,0,0,0,0,1},
  {1,0,1,1,1,1,0,1,1,1,1,1,0,1,1,1,1,0,1},
  {1,0,0,0,0,1,0,0,0,0,0,0,0,1,0,0,0,0,1},
  {1,0,1,1,0,1,1,1,1,1,1,1,1,1,0,1,1,0,1},
  {1,0,0,1,0,0,0,0,0,1,0,0,0,0,0,1,0,0,1},
  {1,0,0,0,0,1,0,0,0,0,0,0,0,1,0,0,0,0,1},
  {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
};

boolean[][] dots = new boolean[ROWS][COLS];

float pacX;
float pacY;
float pacSpeed = 2.4;

int dirX = 0;
int dirY = 0;
int desiredDirX = 0;
int desiredDirY = 0;

void settings() {
  size(COLS * TILE_SIZE, ROWS * TILE_SIZE);
}

void setup() {
  smooth();
  initDots();
  placePacmanAtTile(1, 1);
}

void draw() {
  background(0);
  movePacman();
  eatDotAtPacmanPosition();
  drawMap();
  drawDots();
  drawPacman();
  drawInstructions();
}

void initDots() {
  for (int r = 0; r < ROWS; r++) {
    for (int c = 0; c < COLS; c++) {
      dots[r][c] = (mapData[r][c] == 0);
    }
  }
}

void placePacmanAtTile(int row, int col) {
  pacX = col * TILE_SIZE + TILE_SIZE / 2.0;
  pacY = row * TILE_SIZE + TILE_SIZE / 2.0;
}

void movePacman() {
  if (isNearTileCenter()) {
    snapToTileCenter();

    if (canMove(desiredDirX, desiredDirY)) {
      dirX = desiredDirX;
      dirY = desiredDirY;
    }

    if (!canMove(dirX, dirY)) {
      dirX = 0;
      dirY = 0;
    }
  }

  pacX += dirX * pacSpeed;
  pacY += dirY * pacSpeed;
}

boolean isNearTileCenter() {
  float centerX = tileColFromPixel(pacX) * TILE_SIZE + TILE_SIZE / 2.0;
  float centerY = tileRowFromPixel(pacY) * TILE_SIZE + TILE_SIZE / 2.0;
  return dist(pacX, pacY, centerX, centerY) < pacSpeed + 0.2;
}

void snapToTileCenter() {
  int c = tileColFromPixel(pacX);
  int r = tileRowFromPixel(pacY);
  pacX = c * TILE_SIZE + TILE_SIZE / 2.0;
  pacY = r * TILE_SIZE + TILE_SIZE / 2.0;
}

boolean canMove(int dx, int dy) {
  if (dx == 0 && dy == 0) {
    return true;
  }

  int c = tileColFromPixel(pacX);
  int r = tileRowFromPixel(pacY);
  int nextC = c + dx;
  int nextR = r + dy;

  if (nextR < 0 || nextR >= ROWS || nextC < 0 || nextC >= COLS) {
    return false;
  }

  return mapData[nextR][nextC] == 0;
}

int tileColFromPixel(float x) {
  return int(x / TILE_SIZE);
}

int tileRowFromPixel(float y) {
  return int(y / TILE_SIZE);
}

void eatDotAtPacmanPosition() {
  int c = tileColFromPixel(pacX);
  int r = tileRowFromPixel(pacY);

  if (r >= 0 && r < ROWS && c >= 0 && c < COLS) {
    dots[r][c] = false;
  }
}

void drawMap() {
  noStroke();
  for (int r = 0; r < ROWS; r++) {
    for (int c = 0; c < COLS; c++) {
      if (mapData[r][c] == 1) {
        fill(15, 70, 210);
      } else {
        fill(0);
      }
      rect(c * TILE_SIZE, r * TILE_SIZE, TILE_SIZE, TILE_SIZE);
    }
  }
}

void drawDots() {
  fill(255, 245, 185);
  noStroke();
  for (int r = 0; r < ROWS; r++) {
    for (int c = 0; c < COLS; c++) {
      if (dots[r][c]) {
        float cx = c * TILE_SIZE + TILE_SIZE / 2.0;
        float cy = r * TILE_SIZE + TILE_SIZE / 2.0;
        ellipse(cx, cy, 6, 6);
      }
    }
  }
}

void drawPacman() {
  pushMatrix();
  translate(pacX, pacY);

  float angle = 0;
  if (dirX == 1) angle = 0;
  if (dirX == -1) angle = PI;
  if (dirY == 1) angle = HALF_PI;
  if (dirY == -1) angle = -HALF_PI;
  rotate(angle);

  fill(255, 220, 20);
  noStroke();

  float mouthOpen = radians(35 + 10 * sin(frameCount * 0.25));
  arc(0, 0, TILE_SIZE * 0.8, TILE_SIZE * 0.8, mouthOpen, TWO_PI - mouthOpen, PIE);
  popMatrix();
}

void drawInstructions() {
  fill(255);
  textSize(14);
  textAlign(LEFT, TOP);
  text("WASD to move", 8, 8);
}

void keyPressed() {
  char k = Character.toLowerCase(key);

  if (k == 'w') {
    desiredDirX = 0;
    desiredDirY = -1;
  } else if (k == 's') {
    desiredDirX = 0;
    desiredDirY = 1;
  } else if (k == 'a') {
    desiredDirX = -1;
    desiredDirY = 0;
  } else if (k == 'd') {
    desiredDirX = 1;
    desiredDirY = 0;
  }
}
