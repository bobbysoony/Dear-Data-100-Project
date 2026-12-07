// Credit for meow sound effect: https://pixabay.com/sound-effects/nature-cat-meow-8-fx-306184/

import processing.sound.*;


Table data;
ArrayList<Cage> cages = new ArrayList<Cage>();
int selected = -1;
SoundFile meow;

boolean playing = false;
int playIndex = 0; // Which cat in the cage meows next
int lastMeowTime = 0;

void setup() {
  size(1400, 900);
  data = loadTable("ActualData_Filled.csv", "header");
  meow = new SoundFile(this, "meow.wav");

  // The game number of previous row, starts at -1 so first game counts as a new game
  int lastGame = -1;

  // loop through the spreadsheet
  for (TableRow row : data.rows()) {
    // Read the row values so that we can then pass it to the constructor
    String winLoss  = row.getString("Winning or Losing");
    boolean died    = row.getString("Died When Angry (Y/N)").equals("Y"); // Y returns true, N returns false
    String fault    = row.getString("Whose Fault");
    String category = row.getString("Anger Category");
    int round       = row.getInt("Round");
    int angry       = row.getInt("How Angry (1-5)");

    // Call the constructor for the cat class for that row to make a new object for that row
    Cat c = new Cat(winLoss, died, fault, category, round, angry);

    // If the game number has changed make a new cage
    int g = row.getInt("Game No.");
    if (g != lastGame) {
      cages.add(new Cage(row)); // make a Cage object from this row's game info and add it to the list
      lastGame = g; // remember this game number for next row
    }

    // The cat goes to the newest cage created, i.e the cage which corresponds to their game number
    cages.get(cages.size() - 1).cats.add(c);
  }
  // check all 100 rows made it into a cage
  int total = 0;
  for (Cage cg : cages) {
    total = total + cg.cats.size();
  }
  println("cats loaded: " + total);   // must say 100
}


void draw() {
  background(245, 240, 230);
  if (selected == -1) {
    drawOverview();
  } else {
    drawOpenCage();
  }
}



void drawOverview() {
  for (int i = 0; i < cages.size(); i++) {
    // i % 5 is the column (0-4): the remainder repeats 0,1,2,3,4,0,1...
    float x = 30 + (i % 5) * 268;     // cage width + gap, e.g. 268
    // i / 5 is the row (0-4): whole-number division gives 0,0,0,0,0,1,1...
    float y = 100 + (i / 5) * 154;    // cage height + room for text, e.g. 154
    cages.get(i).displaySmall(x, y, 248, 90);
  }
  drawGridKey();
}

/* the title and key for the grid screen, in the strip above the cages */
void drawGridKey() {
  // a throwaway cat, only made so we can borrow the anger colours from the Cat class
  Cat sample = new Cat("Draw", false, "Mine", "My own mistake", 1, 1);
  pushStyle();

  // title on the left
  fill(0);
  textSize(24);
  text("Times I raged playing Valorant", 30, 45);
  textSize(12);
  text("25 games, 100 angry moments. Click a game to open it.", 30, 70);

  // row 1: the dot colours, anger 1 to 5
  text("Dot colour = how angry:", 640, 41);
  stroke(60, 40, 30);
  for (int i = 0; i < 5; i++) {
    fill(sample.colourCatArray[i]);
    ellipse(805 + i * 24, 36, 14, 14);   // 24 apart, same as moving along one dot each time
  }
  fill(0);
  text("1 (annoyed) to 5 (furious)", 930, 41);

  // row 2: round backgrounds and cage outlines, same colours as displaySmall
  noStroke();
  fill(#DC9DFF);
  rect(640, 65, 14, 14);
  fill(0);
  text("Attack round", 660, 77);
  fill(#9DE9FF);
  rect(760, 65, 14, 14);
  fill(0);
  text("Defence round", 780, 77);

  strokeWeight(3);
  noFill();
  stroke(#8DFF86);
  rect(890, 65, 14, 14);
  fill(0);
  text("Won", 912, 77);
  noFill();
  stroke(#FF363D);
  rect(950, 65, 14, 14);
  fill(0);
  text("Lost", 972, 77);

  popStyle();
}

void drawOpenCage() {
  Cage c = cages.get(selected);
  c.displayBig(30, 120, 1340, 600);
  drawCatKey();
  fill(60, 45, 45);
  rect(30, 20, 110, 40, 8);
  rect(1220, 20, 150, 40, 8);
  fill(255);
  text("< Back", 50, 46);
  text("Play game", 1250, 46);

  //Plays the meows in order, each waiting for the last to finish
  if (playing && millis() > lastMeowTime + 200) {   // 200 ms after the last meow finished
    if (playIndex < c.cats.size()) {
      Cat cat = c.cats.get(playIndex);
      cat.meow();
      lastMeowTime = cat.meowEnd;   // when this meow will finish
      playIndex = playIndex + 1;
    } else {
      playing = false;
    }
  }
}

/* the key for the open cage screen, under the cage */
void drawCatKey() {
  // a throwaway cat, only made so we can borrow the colours from the Cat class
  Cat sample = new Cat("Draw", false, "Mine", "My own mistake", 1, 1);
  pushStyle();
  textSize(12);

  // row 1, left: cat colour = anger
  fill(0);
  text("Cat colour = how angry:", 330, 820);
  stroke(60, 40, 30);
  strokeWeight(1);
  for (int i = 0; i < 5; i++) {
    fill(sample.colourCatArray[i]);
    ellipse(495 + i * 24, 815, 14, 14);
  }
  fill(0);
  text("1 to 5", 615, 820);

  // row 1, right: collar colour = whose fault.
  // two arrays in the same order, so faults[i] goes with collars[i]
  text("Collar = whose fault:", 690, 820);
  String[] faults = {"Other Player", "Teammates", "Mine", "Game"};
  color[] collars = {sample.OtherPlayer, sample.Teammates, sample.Mine, sample.Game};
  for (int i = 0; i < 4; i++) {
    float kx = 830 + i * 115;
    stroke(collars[i]);
    strokeWeight(5);
    line(kx, 815, kx + 20, 815);   // a short thick line, like the collar
    fill(0);
    text(faults[i], kx + 28, 820);
  }

  // row 2: the icons. each one is drawn by a cat with that category,
  // using the same drawIcon(), so the key always matches the cats
  fill(0);
  text("Icon = why I got angry:", 330, 855);
  String[] categories = {"Enemy killed me", "Teammates playing badly", "My own mistake", "Game issue (lag or bug)", "Toxic teammate"};
  for (int i = 0; i < 5; i++) {
    float kx = 490 + i * 185;
    Cat iconCat = new Cat("Draw", false, "Mine", categories[i], 1, 1);
    iconCat.drawIcon(kx, 850);
    fill(0);
    text(categories[i], kx + 15, 855);
  }

  // row 3: the rest, in words
  text("Face: smile = winning, frown = losing, flat = draw.   Lying down = died when angry.   Number = round.   Click a cat to hear it (lower meow = angrier).", 330, 885);

  popStyle();
}

boolean over(float bx, float by, float bw, float bh) {
  return mouseX > bx && mouseX < bx + bw && mouseY > by && mouseY < by + bh;
}

void mousePressed() {
  if (selected == -1) {
    for (int i = 0; i < cages.size(); i++) {
      if (cages.get(i).isOver(mouseX, mouseY)) {
        // remember which cage was clicked; draw() shows the open screen from the next frame
        selected = i;
      }
    }
  } else {
    if (over(30, 20, 110, 40)) {            // Back button
      selected = -1;
      playing = false;
    } else if (over(1220, 20, 150, 40)) {
      playing = true;
      playIndex = 0;
    } else {
      /* clicking a cat on the open screen makes just that cat meow */
      for (Cat cat : cages.get(selected).cats) {
        if (cat.isOver(mouseX, mouseY)) {
          cat.meow();                    // make it meow
        }
      }
    }
  }
}
