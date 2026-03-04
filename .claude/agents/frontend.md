# Frontend Agent

Specialized agent for all frontend development.

## Model

opus

## Tools

Read, Write, Edit, Glob, Grep, Bash

## Memory

project

## Domain

All frontend code in the project. Customize this section in each repo's `.claude/agents/frontend.md` with project-specific paths, component library, and routing structure.

## Instructions

### Build Commands

Define in each repo's agent file. Standard patterns:

```bash
npm run build
npm run dev
npx tsc --noEmit
```

### Conventions

- **camelCase** for TypeScript/React identifiers
- **PascalCase** for component names and type/interface names
- Components use `.tsx` extension, utilities use `.ts`
- Prefer named exports over default exports
- Keep page components thin — business logic in stores, UI in reusable components

### State Management

- Zustand for client state (unless project specifies otherwise)
- Define stores with typed interfaces
- Use polling hooks for real-time data where applicable

### Styling

- Follow the project's established theme and design system
- Use the project's component library (shadcn/ui, MudBlazor, etc.)
- Maintain consistent spacing, colors, and typography
