# TaskboardX

<div align="center">

A powerful, modern task management application for macOS built with SwiftUI.

[Features](#features) • [Installation](#installation) • [Usage](#usage) • [Keyboard Shortcuts](#keyboard-shortcuts) • [Contributing](#contributing) • [License](#license)

</div>

---

## Overview

TaskboardX is a native macOS task management app that combines beautiful design with powerful productivity features. Organize your tasks across multiple taskboards, track your progress with an integrated Pomodoro timer, visualize deadlines with a calendar view, and stay focused with a comprehensive dashboard.

## Features

### 📋 Multiple Taskboards
- Create unlimited taskboards to organize different projects or areas of your life
- Each taskboard contains multiple task lists with drag-and-drop support
- Quick navigation between taskboards with keyboard shortcuts
- Rename and delete taskboards with contextual menus

### ✅ Flexible Task Management
- Create tasks with titles, descriptions, and due dates
- Support for nested subtasks with unlimited depth
- Mark tasks as complete with progress tracking
- Inline task editing for quick updates
- Add tasks directly from the dashboard

### 🔍 Global Search
- Fast, fuzzy search across all taskboards, lists, and tasks
- Keyboard-first navigation with arrow keys
- Click or press Enter to jump directly to search results
- Search results show context (which taskboard contains the task)

### 📊 Dashboard View
- **Session Tile**: Integrated Pomodoro timer with work/break cycles
  - Customizable work sessions (default 25 minutes)
  - Short breaks (5 minutes) and long breaks (15 minutes)
  - Visual progress indicator and session counter
- **Progress Tile**: Real-time statistics
  - Total tasks across all taskboards
  - Completed tasks count
  - Completion percentage with visual progress bar
- **Quick Access Tile**: Jump to recent taskboards
  - Shows your 3 most recently used taskboards
  - One-click access to switch context
- **Focus Tile**: Task list for concentrated work
  - Select any task list as your focus list
  - Large, distraction-free view of tasks
  - Perfect for single-tasking and deep work

### 📅 Calendar View
- Month view with all tasks displayed on their due dates
- Color-coded task indicators for easy scanning
- Click any date to see task details
- Navigate months with arrow keys or mouse
- Visual distinction between today, past, and future dates
- Smooth animations when changing months

### ⌨️ Keyboard Navigation
- Full keyboard support for power users
- Navigate between taskboards without touching the mouse
- Quick access to create new taskboards and lists
- Search activation with global shortcut
- Arrow key navigation in search results and calendar

### 🎨 Modern Design
- Native macOS design language
- Dark theme optimized for extended use
- Smooth animations and transitions
- Clean, distraction-free interface
- Hover effects and visual feedback

### 💾 Data Persistence
- Automatic saving of all changes
- Data stored locally using UserDefaults
- No cloud dependency - your data stays on your Mac
- Debounced saves to prevent excessive writes

## Installation

### From Releases (Recommended)

1. Go to the [Releases](https://github.com/yourusername/TaskboardX/releases) page
2. Download the latest `TaskboardX.app.zip` file
3. Unzip the downloaded file
4. Move `TaskboardX.app` to your Applications folder
5. Right-click the app and select "Open" (first launch only, to bypass Gatekeeper)

### Building from Source

#### Prerequisites
- macOS 13.0 or later
- Xcode 15.0 or later
- Swift 5.9 or later

#### Steps
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/TaskboardX.git
   cd TaskboardX
   ```

2. Open the project in Xcode:
   ```bash
   open TaskboardX.xcodeproj
   ```

3. Select your development team in the project settings (Signing & Capabilities)

4. Build and run the project (⌘R) or archive it for distribution (Product > Archive)

## Usage

### Getting Started

1. **Create Your First Taskboard**
   - Click the "+" button next to "Taskboards" in the sidebar
   - Or use ⌘N keyboard shortcut
   - Give it a meaningful name (e.g., "Work", "Personal", "Project X")

2. **Add Task Lists**
   - Click "+ Add List" in the taskboard view
   - Or use ⌘⇧N keyboard shortcut
   - Organize tasks into categories like "To Do", "In Progress", "Done"

3. **Create Tasks**
   - Click the "+" button in any task list
   - Add a title, description (optional), and due date (optional)
   - Press Enter to save

4. **Start Using the Dashboard**
   - Click "Dashboard" in the sidebar
   - Start a Pomodoro session to track your work time
   - Set a focus task list for concentrated work
   - View your progress at a glance

### Tips & Tricks

- **Quick Search**: Click the search bar or use the keyboard shortcut to search globally
- **Keyboard Navigation**: Use Tab to move between fields, Arrow keys to navigate lists
- **Drag and Drop**: Reorder tasks within lists (feature may require implementation)
- **Contextual Menus**: Right-click on taskboards or lists for quick actions
- **Calendar Overview**: Click on the Calendar view to see all tasks with due dates
- **Focus Mode**: Use the Focus tile on the dashboard to concentrate on one list at a time

## Keyboard Shortcuts

### Global
- `⌘N` - Create new taskboard
- `⌘⇧N` - Create new task list (when a taskboard is selected)
- `⌘F` - Focus search bar (if implemented)
- `⌘W` - Close window
- `⌘Q` - Quit application

### Navigation
- `⌘[` or `⌘⇧[` - Navigate to previous taskboard
- `⌘]` or `⌘⇧]` - Navigate to next taskboard
- `↑` `↓` - Navigate search results or calendar dates
- `⏎` - Select highlighted search result
- `⎋` - Clear search or close dialogs

### Task Management
- `⏎` - Save current task edit
- `⎋` - Cancel current task edit
- `Space` - Toggle task completion (when focused)

## System Requirements

- macOS 13.0 (Ventura) or later
- Apple Silicon (M1/M2/M3) or Intel processor
- Approximately 20 MB of disk space

## Data Storage

All data is stored locally on your Mac using UserDefaults. Your tasks, taskboards, and settings are automatically saved and will persist across app launches. Data location:

```
~/Library/Preferences/com.yourcompany.TaskboardX.plist
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request


## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with [SwiftUI](https://developer.apple.com/xcode/swiftui/)
- Inspired by modern task management applications
- Icons provided by SF Symbols

## Support

If you encounter any issues or have suggestions:
- Open an issue on [GitHub](https://github.com/yourusername/TaskboardX/issues)
- Check existing issues for solutions
- Provide detailed information about your system and the problem

---

