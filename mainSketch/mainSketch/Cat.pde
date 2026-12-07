class Cat {
  color catColour;
  color collar;
  boolean died;
  String winLoss;   // "Winning", "Losing" or "Draw"
  String fault;
  String category;
  int round;
  int angry;        // stored as 0-4 (anger minus 1)
  int meowEnd = 0;   // millis() time when this cat's meow finishes, for the highlight

  // where the cat was last drawn, so isOver() knows where it is
  float x, y;

  color cream     = #FFF1D6;   // 1
  color creamyred = #FFC2A8;   // 2
  color red       = #FF6F5E;   // 3
  color darkyred  = #E8222B;   // 4
  color darkred   = #B0001E;   // 5
  color[] colourCatArray = {cream, creamyred, red, darkyred, darkred};

  color Teammates = #37CFF7;
  color Mine = #D23FDE;
  color Game = #8E8E8E;
  color OtherPlayer = #37F762;

  Cat(String winLoss, boolean died, String fault, String category, int round, int angry) {
    //Assigns basic variables
    this.winLoss = winLoss;
    this.died = died;
    this.fault = fault;
    this.category = category;
    this.round = round;
    this.angry = angry - 1;

    //Assigns the colour of the cat to how angry I am from the data
    catColour = colourCatArray[this.angry];

    //Assigns the colour of the collar to whose fault it is
    switch(fault) {
    case "Teammates":
      collar = Teammates;
      break;
    case "Mine":
      collar = Mine;
      break;
    case "Game":
      collar = Game;
      break;
    case "Other Player":
      collar = OtherPlayer;
      break;
    }
  }

  /* draws this cat at x,y: lying down if it died, sitting up if not.
   colour = anger
   face = winning/losing/draw
   collar = whose fault
   icon = anger category
   number = the round */
  void display(float x, float y) {
    this.x = x;
    this.y = y;
    pushStyle();                      // save the current colours, so this cat's styles don't leak onto the next thing drawn
    // yellow ring while this cat is meowing, so you can see which one is playing
    if (millis() < meowEnd) {
      noFill();
      stroke(#FFD400);
      strokeWeight(4);
      ellipse(x, y - 30, 70, 90);
    }
    fill(catColour);
    stroke(60, 40, 30);
    strokeWeight(1);
    float hx, hy;                     // where the head goes
    if (died) {
      ellipse(x - 4, y - 11, 44, 24);  // body: wide and flat (lying)
      hx = x + 20;
      hy = y - 20;
    } else {
      ellipse(x, y - 18, 34, 36);       // body: tall (sitting)
      hx = x;
      hy = y - 45;
    }
    // ears: drawn before the head, so the head covers their bottoms and only the tips poke out
    triangle(hx - 14, hy - 6, hx - 12, hy - 22, hx - 2, hy - 14);   // left ear
    triangle(hx + 14, hy - 6, hx + 12, hy - 22, hx + 2, hy - 14);   // right ear
    ellipse(hx, hy, 32, 32);              // head
    // eyes: two small black ellipses
    fill(1);
    circle(hx-5, hy-5, 5);
    circle(hx+5, hy-5, 5);

    // face
    noFill();
    if (winLoss.equals("Winning")) {
      arc(hx, hy + 2, 14, 10, 0, PI);  // smile: the bottom half of an ellipse (angles in radians, PI = half a turn)
    } else if (winLoss.equals("Losing")) {
      arc(hx, hy + 8, 14, 10, PI, TWO_PI);  // frown
    } else {
      line(hx - 6, hy + 6, hx + 6, hy + 6);          // draw: flat mouth
    }

    stroke(collar);
    strokeWeight(5);
    line(hx - 12, hy + 16, hx + 12, hy + 16);   // collar
    drawIcon(hx, hy - 36);
    // round number: white on the two dark reds, black on the lighter colours
    if (angry >= 3) fill(255);
    else fill(0);
    textAlign(CENTER, CENTER);         // the x, y below is the middle of the text, not its bottom-left
    if (died) text(round, x - 4, y - 11);   // middle of the lying body
    else text(round, x, y - 18);            // middle of the sitting body
    popStyle();                       // put the saved colours back
  }

  /* draws the little icon above the cat's head that shows its anger category.
   each category gets its own shape and colour */
  void drawIcon(float x, float y) {
    pushStyle();   // so the collar's thick stroke doesn't leak in, and the icon doesn't leak out
    switch (category) {
    case "Enemy killed me":
      // red crosshair: a ring with 4 ticks poking out of it
      noFill();
      stroke(#E0352B);
      strokeWeight(2);
      circle(x, y, 12);
      line(x, y - 9, x, y - 3);    // top tick
      line(x, y + 3, x, y + 9);    // bottom tick
      line(x-9, y, x-3, y);        // left tick
      line(x+3, y, x+9, y);        // right tick
      break;
    case "Teammates playing badly":
      // blue down arrow: a thick line, then a triangle pointing down under it
      stroke(#2F6FE0);
      strokeWeight(3);
      line(x, y - 8, x, y + 2);
      noStroke();
      fill(#2F6FE0);
      triangle(x - 6, y + 1, x + 6, y + 1, x, y+10);   // third corner is the tip
      break;
    case "My own mistake":
      // purple "!": same thick line as the arrow, then a dot under it
      stroke(#9B3FD6);
      strokeWeight(3);
      line(x, y - 8, x, y + 2);
      noStroke();
      fill(#9B3FD6);
      circle(x, y + 7, 4);
      break;
    case "Game issue (lag or bug)":
      // signal bars: 3 bars getting taller, all with their bottoms at y + 7,
      // only the first filled in, so it reads as a bad connection
      noStroke();
      fill(60);
      rect(x - 8, y + 2, 4, 5);
      fill(180);                   // light grey for the "missing" bars
      rect(x - 2, y - 2, 4, 9);
      rect(x + 4, y - 6, 4, 13);     // tallest bar: top = bottom (y + 7) - height
      break;
    case "Toxic teammate":
      // green speech bubble: an oval with a tail, and 3 white dots for "..."
      noStroke();
      fill(#2FA84F);
      ellipse(x, y, 18, 13);
      triangle(x - 6, y + 3, x - 2, y + 5, x - 8, y + 10);   // the tail, bottom left
      fill(255);
      circle(x - 4, y, 2.5);
      circle(x, y, 2.5);
      circle(x + 4, y, 2.5);
      break;
    }
    popStyle();    // put the cat's styles back
  }

  /* returns true if the mouse is close to this cat (a circle check, not a box) */
  boolean isOver(float mx, float my) {
    // dist() = straight-line distance between the mouse and the middle of the cat
    return dist(mx, my, x, y - 20) < 25;
  }

  /* plays the meow, lower pitched the angrier the cat was */
  void meow() {
    // map() turns anger 0-4 into a playback speed; slower playback = lower pitch
    float rate = map(angry, 0, 4, 1.4, 0.6);  // calm = high, angry = low
    meow.play(rate, 1.0);                     // rate, volume (1.0 = full)
    // duration() is the sound's length in seconds; slower rate = it lasts longer
    meowEnd = millis() + int(meow.duration() / rate * 1000);
  }
}
