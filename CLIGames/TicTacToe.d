// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 24th November, 2026

// @learning @d @games @journey
// got the basic random AI working on 25th November, 2026

import std.stdio;
import std.string;
import std.conv : to, ConvException;
import std.algorithm : all;
import std.random : uniform;

enum GridState {
  O,
  X,
  None
}

immutable int[3][8] winStates = [
  [0, 1, 2],
  [3, 4, 5],
  [6, 7, 8],
  [0, 3 ,6],
  [1, 4, 7],
  [2, 5, 8],
  [0, 4, 8],
  [2, 4, 6]
];

class TicTacToe {
  GridState[9] gridState;
  GridState playerType;
  GridState computerType;
  GridState gameOutcome;
  string playerName;
  bool isGameRunning;
  bool isPlayerTurn;

  void evokeGame() {
    gridState[] = GridState.None;
    writeln("++ Welcome to D TicTacToe ++");
    writeln("Please let us know your name:");
    this.playerName = readln().strip();
    writeln("Welcome ", playerName, "!!");

    evokeGameRules();
  }

  void evokeGameRules() {
    writeln("\nHere are the basic rules for our 3×3 TicTacToe gameplay:\n");
    writeln("The game grid looks like:");
    writeln("  0 | 1 | 2  ");
    writeln("  3 | 4 | 5  ");
    writeln("  6 | 7 | 8  \n");
    
    writeln("You enter the number to fill in that block.");

    writeln("What would you like to play as?\nEnter 1 for 'O' & 0 for 'X'.");
    this.playerType = readln().strip() == "1" ? GridState.O : GridState.X;
    this.computerType = playerType == GridState.O ? GridState.X : GridState.O;

    writeln("Shall we begin? Would you like to play first? Enter Y/N.");
    this.isPlayerTurn = readln().strip().toUpper() == "Y";
    this.isGameRunning = true;
    evokeGameLoop();
  }

  void evokeGameState() {
    for (size_t i = 0; i < 3; i++) {
      string t0 = getTileVariant(gridState[3 * i]);
      string t1 = getTileVariant(gridState[3 * i + 1]);
      string t2 = getTileVariant(gridState[3 * i + 2]);
      writeln("  ", t0, " | ", t1, " | ", t2, "  \n");
    }
  }

  string getTileVariant(GridState tile) {
    // ANSI colour codes
    enum reset = "\033[0m";
    final switch (tile) {
      case GridState.O: return "\033[32mO" ~ reset;
      case GridState.X: return "\033[31mX" ~ reset;
      case GridState.None: return "\033[36m_" ~ reset;
    }
  }

  void evokeGameLoop() {
    while (isGameRunning) {
      if (isPlayerTurn) {
        evokeGameState();
        auto playerChoice = getValidPlayerMove();
        gridState[playerChoice] = playerType;
        bool isGameOver = checkGameOver(gridState);
        if (!isGameOver) {
          isPlayerTurn = false;
        } else {
          isGameRunning = false;
          declareGameOutcome();
        }
      } else {
        writeln("My Turn");
        int computerChoice = playWeakAI(gridState);
        writeln("I play: ", computerChoice);
        gridState[computerChoice] = computerType;
        bool isGameOver = checkGameOver(gridState);
        if (!isGameOver) {
          isPlayerTurn = true;
        } else {
          isGameRunning = false;
          declareGameOutcome();
        }
      }
    }
  }

  bool checkPlayerWin(GridState[9] state) {
    for (size_t i = 0; i < winStates.length; i++) {
      auto candidate = winStates[i];
      bool outcome = candidate[].all!((index) => state[index] == playerType);
      if (outcome) {
        return outcome;
      }
    }
    return false;
  }
  
  bool checkComputerWin(GridState[9] state) {
    for (size_t i = 0; i < winStates.length; i++) {
      auto candidate = winStates[i];
      bool outcome = candidate[].all!((index) => state[index] == computerType);
      if (outcome) {
        return outcome;
      }
    }
    return false;
  }

  bool checkGameDraw(GridState[9] state) {
    bool isFilled = state[].all!((tile) => tile != GridState.None);
    return isFilled && !checkPlayerWin(state) && !checkComputerWin(state);
  }

  bool checkGameOver(GridState[9] state) {
    if (checkPlayerWin(state) || checkComputerWin(state) || checkGameDraw(state)) {
      return true;
    } else {
      return false;
    }
  }

  void declareGameOutcome() {
    if (checkPlayerWin(gridState)) {
      writeln("You Win!! 🥺🥺\n");
    } else if (checkComputerWin(gridState)) {
      writeln("I win!! 😎😎\n");
    } else {
      writeln("Game Draw!! 😞😞\n");
    }
    writeln("Would like to play again? Enter Y/N:");
    bool playAgain = readln().strip().toUpper() == "Y" ? true : false;
    gridState[] = GridState.None;
    isGameRunning = playAgain;
  }

  int getValidPlayerMove() {
    while (true) {
      writeln("Your turn:");
      try {
        int choice = readln().strip().to!int();
        if (0 <= choice && choice <= 8 && gridState[choice] == GridState.None) {
          return choice;
        }
        writeln("Invalid choice: either the tile if occupied or out of range!");
      } catch (ConvException) {
        writeln("Please enter a valid input from 0 to 8:");
      }
    }
  }

  int playWeakAI(GridState[9] state) {
    size_t[] emptyTiles;
    foreach(i, tile; state) {
      if (tile == GridState.None) {
        emptyTiles ~= i;
      }
    }
    return cast(int) emptyTiles[uniform(0, emptyTiles.length)];
  }
}

void main() {
  auto game = new TicTacToe();
  game.evokeGame();
}