class Cage {
  int gameNo;
  String map;
  int ourScore, theirScore;
  String result;             // "Win" or "Loss"
  String startSide;          // "Attack" or "Defence"
  int matchLength;
  // every cat from this game, added in setup()
  ArrayList<Cat> cats = new ArrayList<Cat>();

  // where the cage was last drawn, so isOver() knows where to check for clicks
  float x, y, w, h;

  // makes a new cage using the first row of a game, every row in a game has the same game info
  Cage(TableRow row) {
    gameNo      = row.getInt("Game No.");
    map         = row.getString("Map");
    ourScore    = row.getInt("Final Our Score");
    theirScore  = row.getInt("Final Their Score");
    result      = row.getString("Game Result (W/L)");
    startSide   = row.getString("Starting Side");
    matchLength = row.getInt("Match Length (mins)");
  }

  // returns how many rounds were played, one team wins every round so it's both scores added
  int rounds() {
    return ourScore + theirScore;
  }

  // returns true if we were attacking in this round
  boolean attackRound(int round) {
    // rounds 1-12 are on the side we started on, then after round 24 (overtime) the side swaps every round,
    // so the odd overtime rounds (25, 27...) are back on our starting side
    boolean startingSide = round <= 12 || (round > 24 && round % 2 == 1);

    if (startSide.equals("Attack")) {
      return startingSide;  // started on attack, so we attack when we're on our starting side
    } else {
      return !startingSide; // started on defence, so it's the opposite
    }
  }

  // draws the small cage for the grid screen
  void displaySmall(float x, float y, float w, float h) {
    // save where the cage is drawn, so isOver() can check clicks later
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    float roundW = w / rounds();   // width of one round's strip, so longer games have thinner strips

    // first loop goes through every round and draws its background strip and bar
    noStroke();
    for (int r = 1; r <= rounds(); r++) {
      if (attackRound(r)) fill(#DC9DFF); // attack rounds are pink
      else fill(#9DE9FF);                // defence rounds are blue
      rect(x + (r - 1) * roundW, y, roundW, h);  // round r starts r-1 strips in from the left
      float mx = x + (r - 0.5) * roundW;         // the middle of round r
      stroke(150);
      strokeWeight(1);
      line(mx, y, mx, y + h);
      noStroke();
    }

    // outline of the cage, drawn once after the strips, green if we won and red if we lost
    noFill();
    strokeWeight(3);
    if (result.equals("Win")) stroke(#8DFF86);
    else stroke(#FF363D);
    rect(x, y, w, h);
    noStroke();

    // second loop goes through every cat in this game and draws a dot on its round
    strokeWeight(1);
    stroke(1);
    for (Cat c : cats) {
      float cx = x + (c.round - 0.5) * roundW;  // the middle of the round the cat happened in
      fill(c.catColour);                        // the dot is the cat's anger colour
      ellipse(cx, y + h / 2, 12, 12);
    }
    noStroke();

    // the text under the cage, drawn once after both loops
    fill(0);
    text("Game " + gameNo + " · " + map, x, y + h + 18);
    text("Score " + ourScore + ":" + theirScore + " · " + result, x, y + h + 36);
  }

  /* draws the opened cage big: a pink/blue strip, bar and number for every round,
     the win/loss outline, every cat on its round's bar, and the game info underneath */
  void displayBig(float x, float y, float w, float h) {
    float roundW = w / rounds();
    int prevRound = -9;
    boolean prevUp = false;

    noStroke();
    for (int r = 1; r <= rounds(); r++) {
      if (attackRound(r)) fill(#DC9DFF); // attack rounds are pink
      else fill(#9DE9FF);                // defence rounds are blue
      rect(x + (r - 1) * roundW, y, roundW, h);  // round r starts r-1 strips in from the left
      float mx = x + (r - 0.5) * roundW;         // the middle of round r
      stroke(150);
      strokeWeight(1);
      line(mx, y, mx, y + h);
      fill(0);
      text(r, mx - 4, y + h + 18);
      noStroke();
    }

    noFill();
    strokeWeight(3);
    if (result.equals("Win")) stroke(#8DFF86);
    else stroke(#FF363D);
    rect(x, y, w, h);
    noStroke();

    // put each cat on its round's bar. cats in back-to-back rounds would overlap,
    // so the second one in a run goes up on a shelf
    for (Cat c : cats) {
      // go up a shelf only if this cat is in the round straight after the last cat AND the last cat
      // stayed on the floor (so three cats in a row go floor, shelf, floor)
      boolean up = (c.round == prevRound + 1) && !prevUp;
      float cx = x + (c.round - 0.5) * roundW;
      float cy = y + h - 10;
      if (up) cy = cy - 100;   //shelf height
      c.display(cx, cy);
      // remember this cat for the next one in the loop
      prevRound = c.round;
      prevUp = up;
    }

    // the text under the cage, drawn once after both loops
    fill(0);
    text("Game " + gameNo + " · " + map, x, y + h + 45);
    text("Score " + ourScore + ":" + theirScore + " · " + result + " · " + matchLength + " mins", x, y + h + 60);
  }

  // returns true if the mouse is inside this cage
  // it has to be right of the left edge, left of the right edge, below the top and above the bottom
  boolean isOver(float mx, float my) {
    return mx > x && mx < x + w && my > y && my < y + h;
  }
}
