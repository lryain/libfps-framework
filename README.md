# liblast-framework

**liblast-framework** is a Godot addon that provides core systems and components used in the open-source arena shooter game **Liblast**. The framework is designed to be modular and reusable, allowing developers to incorporate its systems into similar games or to extend its functionality.

## Features

### Character System
- **Basic Character**: A character system for player and NPC characters, supporting movement, actions, and interactions within the game world.

### Interaction System
- **Seat System**: Enables characters to enter and exit vehicles or stationary seats with associated controls and animations.
- **Interaction Nodes**: Objects within the game world that can be interacted with, such as items, doors, and switches.

### Movement and World Interaction
- **Moving Platforms**: Tools to create and manage platforms that move along predefined paths.
- **Entity Component System**: An ECS (Entity Component System) architecture to manage game objects and their interactions.
- **Snapshots/State Replay System**: A system for capturing and replaying game states, including a GUI for scrubbing through scenes.

### Vehicles
- **Vehicle System**: Supports various types of vehicles that can be operated by characters, with customizable physics and controls.

### Menu System
- **Menu System**: A menu interface system for in-game and main menu interfaces.

### Virtual Devices
A set of scripts that can be attached to any `Node3D`, allowing for the creation of interactive objects in the game world.

- **Device (Base Class)**: The base class for all virtual devices, providing shared functionality and interfaces.
- **Radio**: A communication system for chat and messaging, which can be used by players or as components for game modes and missions. Radio channels use custom resources for managing communication.
- **Display**: Devices that render 2D viewports within the 3D world, capable of showing interactive buttons, touchscreens, or other visual elements.
- **Application**: Interface devices that provide specific functions within the game world, such as a speedometer for a vehicle.
- **Computer**: A central system that connects multiple devices, allowing them to communicate and function together. Computers can use applications to interact with connected devices, enabling interactions like opening doors, activating lasers, or controlling elevators.
