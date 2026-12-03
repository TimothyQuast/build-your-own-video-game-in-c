# Making Asteroids Dangerous 
Now, games aren't very fun if you can't die horribly. So we're going to make our
asteroids blow our pilot to smithereens. By the end of this lesson, you should
be able to make your game turn the jet into a red circle (representing an explosion)
whenever it makes contact with an asteroid. 

![Dangerous Asteroids!](dangerous-asteroids.gif "Dangerous Asteroids")

By the way, yes I know: explosions don't actually work in space. Just pretend. 

## Jet Exploded
After you define the jet, add an `int` called `jet_exploded`, which we will initialize as
`0` for false:

```c
Jet jet = (Jet) {
    .position = (Vector2){ SCREEN_WIDTH / 2, SCREEN_HEIGHT * 2 / 3 }
};
int jet_exploded = 0; // add this line
```

So we start out, not having exploded. 

## Drawing a Red Circle 
Now, if `jet_exploded`, we want to draw a red circle instead of a blue triangle.
We will used `DrawCircle` from raylib, which has the declaration:
```c
void DrawCircle(int centerX, int centerY, float radius, Color color);                              // Draw a color-filled circle
```

We will worry about how to set `jet_exploded` to true in a moment. 
For now add this code to your drawing section, around the `DrawTriangle`: 

```c
if (jet_exploded) {
    // TODO calculate centerX, centerY, and radius in a way that makes sense. 
    // given the jet's position and size.
    DrawCircle(
        0, // centerX
        0, // centerY
        42, // radius
        RED
    );
}
else {
    DrawTriangle(jet.v3, jet.v2, jet.v1, BLUE); // already exists.
}
```

Once you've populated `DrawCircle`, temporarily set `jet_exploded` to 1 instead of 0:

```c
int jet_exploded = 1; // change this line
```

Run the game. You should be flying around as a red circle instead of a blue triangle. 
It's silly to be able to fly around as an explosion. We will fix that later. For now, 
set `jet_exploded` back to 0.

```c
int jet_exploded = 0; // change this line
```
How should we set `jet_exploded` to 1 in the game logic?

## Exploding the Jet
To see if the jet exploded, we will use `CheckCollisionRecs` from raylib. 
It is declared like so:

```c
bool CheckCollisionRecs(Rectangle rec1, Rectangle rec2);                                           // Check collision between two rectangles
```

This function takes 2 `Rectangle` structs as parameters and returns a `bool` value.
The `Rectangle` struct is defined like so:

```c
typedef struct Rectangle {
    float x;                // Rectangle top-left corner position x
    float y;                // Rectangle top-left corner position y
    float width;            // Rectangle width
    float height;           // Rectangle height
} Rectangle;
```

In the `step_asteroids` function, we are already looping through all of the asteroids.
That will be a good place to check, for each asteroid, whether or not the asteroid has 
collided with the jet. If any asteroid has collided with the jet, the jet will explode. 
Tragic. 

Inside of for loop, add code that does as follows: 

```c
// pre-existing code // // // // // // // // // // // // // // // // // // 
for (int i = 0; i < NUM_ASTEROIDS; i++){ 
    if (asteroids[i].exists) { 
        asteroids[i].position.y += ASTEROID_SPEED; 
        if (asteroids[i].position.y > SCREEN_HEIGHT) { 
            asteroids[i].exists = 0; 
        } 
// // // // // // // // // // // // // // // // // // // // // // // // 

        // TODO: add code that does the following:
        // if asteroid rectangle collides with jet rectangle
        //      set jet_exploded to 1.
    }
}
```

Here is an example of how to call `CheckCollisionRecs` in a conditional:

```c
// Example
// See if you can apply this example to our situation with the asteroids and the jet.
// How can we express an asteroid/jet's size and position as a rectangle?
if ( 
    CheckCollisionRecs(
        (Rectangle){ 0, 0, 10, 10},
        (Rectangle){ 5, 5, 10, 10},
    )
) {
    printf("The rectangles collided!");
} else {
    printf("The rectangles did not collide.");
}
```

Once you've implemented the collision code in `step_asteroids`, run the game and see if you
can crash your jet and blow it up. Can you still move after you explode?

## What Happens After Exploding?
Once the jet explodes, the game is over. We won't implement a way to "unexplode" the jet. 
We can deal with reseting the game and/or allowing the player to play again later. 
For now, lets make the jet incapable of moving after it explodes. 

This is actually extremely simple. We call the function `handle_movement` at the 
top of our render loop in `main`. All we have to do is put it behind a conditional like so:

```c
    if (!jet_exploded) {
        handle_movement();
    }
```
Now the movement function will only be called if the jet is not exploded. 

Run the game again and you should see that you stop being able to move after the 
jet explodes.

[<-- Previous Lesson](../0003/README.md)  
[Next Lesson -->](../0005/README.md)  
[Back to Index](../../README.md)
