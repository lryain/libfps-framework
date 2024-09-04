# liblast-framework

**liblast-framework** is a Godot addon that provides core systems and components used in the open-source arena shooter game **Liblast**. The framework is designed to be modular and reusable, allowing developers to incorporate its systems into similar games or to extend its functionality.

### Networking & ECS
- **Networking Suite**: Pings and connecting things..
- **Snapshots/State Replay System**: A system for capturing and replaying game states, including a GUI for scrubbing through scenes.
- **Entity Component System**: An ECS (Entity Component System) architecture that uses state snapshots for networking.

## Entities
### Character
- **Basic Character**: A character system for player and NPC characters, supporting movement, actions, and interactions within the game world.
- **Interaction**: Objects within the game world that can be interacted with, such as items, doors, and switches.
- **Input Signals**: All inputs are signals that are output from the character into the scene.
### Seat
- **Seat**: Enables characters to enter and exit stationary seats. Using a gltf extension OMI_seat to correct the armature position.
- **Vehicle Seat**: Enables characters to enter and exit vehicles or moving seats. has flag `is_pilot`
### Vehicles
- **Vehicle System**: Supports various types of vehicles that can be operated by characters, with customizable physics and controls.
### Objects
- **Mover**: Supports doors, jumppads, platforms.
- **more soon..**: levers, buttons, hoppers... 


### Menu System
- **Menu System**: A menu interface system for in-game and main menu interfaces.
- **Character Menu**: A menu to show your character and customise, rename, add colors, etc.
- **Crosshair Menu**: A menu to show your crosshair and edit the look and style of it.
- **Console**: A console for interacting with the game world.


### Virtual Devices
A set of scripts that can be attached to any `Node3D`, allowing for the creation of interactive objects in the game world.

- **Device (Base Class)**: The base class for all virtual devices, providing shared functionality and interfaces.
- **Radio**: A communication system for chat and messaging, which can be used by players or as components for game modes and missions. Radio channels are custom resources RadioChannel class for managing communication.
- **Display**: Devices that render 2D viewports within the 3D world, capable of showing interactive buttons, touchscreens, or other visual elements.
- **Application**: Interface devices that provide specific functions within the game world, such as a speedometer for a vehicle.
- **Computer**: A central system that connects multiple devices and displays, allowing them to communicate and function together. Computers can use applications to interact with connected devices, enabling interactions like opening doors, activating lasers, or controlling elevators.
