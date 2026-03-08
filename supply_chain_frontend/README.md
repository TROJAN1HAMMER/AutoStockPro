# AI Inventory Frontend

Welcome to the AI Inventory frontend project! This is a modern, responsive web application built with React and Vite. It serves as the user interface for managing your restaurant's inventory, displaying data intuitively and efficiently.

## 🛠 Features & Technologies Stack

This project is built using a robust modern web development stack:

- **Framework**: [React 18](https://reactjs.org/) powered by [Vite](https://vitejs.dev/) for extremely fast development and building.
- **Routing**: [React Router](https://reactrouter.com/) for client-side navigation.
- **Styling**: [Tailwind CSS](https://tailwindcss.com/) for utility-first, highly customizable styling.
- **UI Components**:
  - [Shadcn UI](https://ui.shadcn.com/) (using Radix UI Primitives) for accessible, unstyled components.
  - [HeroUI](https://heroui.com/) (`@heroui/*`)
  - [Chakra UI](https://chakra-ui.com/)
- **Animations**: [Framer Motion](https://www.framer.com/motion/) for smooth UI transitions and interactions.
- **Forms**: [React Hook Form](https://react-hook-form.com/) for efficient, flexible form state management.
- **Data Visualization & Utilities**:
  - `recharts` for charting and analytical views.
  - `date-fns` for date manipulation.
  - `react-beautiful-dnd` for drag-and-drop lists.
  - `react-big-calendar` for event and schedule management.
- **Icons**: [Lucide React](https://lucide.dev/), [HeroIcons](https://heroicons.com/), and [Iconify](https://iconify.design/).

## 📁 Directory Structure
The core application code is located inside the `src/` directory.

```text
src/
├── api.js         # Axios/Fetch API utility wrappers for communicating with the backend.
├── assets/        # Static assets like images, SVGs, and fonts.
├── components/    # Reusable UI component elements (cards, buttons, modals, input fields).
├── hooks/         # Custom React hooks containing reusable logic and state.
├── lib/           # Utility functions (e.g., `tailwind-merge` class helpers).
├── pages/         # Full page views corresponding to route navigation.
└── routes/        # Configuration defining the application's page routing.
```

## 🚀 Getting Started

To get the application running locally on your machine, follow these steps:

### Prerequisites
Make sure you have [Node.js](https://nodejs.org/) installed on your machine.

### Installation & Setup

1. **Install dependencies:**
   Wait for the installation to finish to make sure all libraries (Tailwind, Radix, HeroUI, etc.) are available.
   ```bash
   npm install
   # or
   yarn install
   ```

2. **Start the development server:**
   This will run Vite's Fast Refresh server and launch the project locally.
   ```bash
   npm run dev
   # or
   yarn dev
   ```
   Open [http://localhost:5173](http://localhost:5173) (or the port specified in your console) to view it in the browser.

### Building for Production

When you are ready to prepare a production-ready application bundle:

1. Build the source code:
   ```bash
   npm run build
   ```
   This will generate a `dist/` directory containing minified and optimized production code.

2. Preview the production build locally:
   ```bash
   npm run preview
   ```

## 🧹 Linting

This template is configured with basic ESLint rules (with hooks) to ensure code quality.

To check for lint issues:
```bash
npm run lint
```
