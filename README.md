# Floppy Ball

A cute Flappy Bird-style arcade game built in Lua with **LÖVE (Love2D)**, featuring built-in pastel visuals and a one-click Windows build script (`Build.bat`).

## Features

* **Cute Arcade Gameplay:** Bobbing start screen, squash-and-stretch jump animation, gravity physics, score tracking, and session high score.
* **Built-In Pastel Visuals:** Uses clean procedural pastel shapes for the sky, pipes, ground, and ball out of the box—no external texture folder required.
* **One-Click Windows Build:** Includes `Build.bat` to package `main.lua` and `conf.lua` into `Floppy Ball.exe`.

## Controls

* **Flop / Jump / Start / Retry:** `Space`, `Up Arrow`, `W`, or `Left Mouse Click`
* **Quit:** `Esc`

## Project Structure

```text
Floppy Ball/
├── conf.lua
├── main.lua
├── Build.bat
├── .gitignore
└── README.md

```

## Running & Building

### Prerequisites

* Install **LÖVE (Love2D)** for Windows from [love2d.org](https://love2d.org/) (default path: `C:\Program Files\LOVE`).

### Run During Development

From the project folder in PowerShell:

```powershell
& "C:\Program Files\LOVE\love.exe" .

```

### Build `Floppy Ball.exe`

1. Open `Build.bat` and verify that `LOVE_DIR` points to your LÖVE installation folder.
2. Run `Build.bat` to generate `Floppy Ball.exe`.
3. Make sure the LÖVE `.dll` files (such as `love.dll`, `lua51.dll`, `SDL2.dll`, `OpenAL32.dll`, `mpg123.dll`, `msvcp120.dll`, and `msvcr120.dll`) are placed alongside `Floppy Ball.exe` when running or distributing the executable.