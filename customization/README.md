# Customization Guide

How to tailor PTS-PIPELINE for your specific project.

## Adding New Employees (Agents)

1. Copy the template:
   ```bash
   cp PTS-PIPELINE/Corporate/Employees/_TEMPLATE.md \
      PTS-PIPELINE/Corporate/Employees/{new-agent}.md
   ```

2. Edit the new file:
   - Set the `name`, `department`, `model`, and `cost_tier` in frontmatter
   - Define the role, expertise, and constraints
   - Specify invocation triggers (file patterns or conditions)

3. Register in the roster:
   - Add a row to `PTS-PIPELINE/Corporate/Employees/_ROSTER.md`

4. Done. The agent is immediately available for dispatch.

### Example: Adding a Database Admin

```markdown
---
name: "database-admin"
department: "Engineering"
model: "opus"
cost_tier: "$$$"
triggers:
  - "migrations/**"
  - "src/models/**"
  - "*.sql"
---

# Database Admin

## Role
Database specialist for schema design, query optimization, and migrations.
...
```

## Adding Project Rules

Create rule files that Claude loads as project instructions:

1. Create a `.md` file in `PTS-PIPELINE/AI-TOOLS/claude/rules/` (or wherever
   your `.claude/rules/` symlink points)

2. Common rules to add:
   - **Language conventions** — naming, formatting, import ordering
   - **Architecture boundaries** — which components can import which
   - **Security rules** — banned patterns, required practices
   - **CI compliance** — checks that must pass before commit
   - **Documentation rules** — what must be documented and where

### Example: Rust Conventions Rule

```markdown
# Rust Conventions

- Use `thiserror` for library errors, `anyhow` for application errors
- All public functions must have doc comments
- Use `tracing` for logging, never `println!`
- Run `cargo fmt --all` before every commit
```

## Extending Workflows

Add new slash commands by creating `.md` files in
`PTS-PIPELINE/AI-TOOLS/claude/commands/`.

### Example: Adding a /deploy Command

Create `PTS-PIPELINE/AI-TOOLS/claude/commands/deploy.md`:

```markdown
# /deploy — Deployment Workflow

Deploy the current branch to the staging environment.

## Steps
1. Verify all CI checks pass
2. Build production artifacts
3. Push to staging environment
4. Run smoke tests
5. Report deployment status
```

The command is immediately available as `/deploy` in Claude CLI.

## Configuring Model Tiers

Each agent has a `model` and `cost_tier` in its frontmatter. Adjust these
based on your budget and quality requirements:

| Tier | Model | Best For | Cost |
|------|-------|----------|------|
| **$** | haiku / gpt-4o-mini | Simple formatting, linting, boilerplate | Low |
| **$$** | sonnet / gpt-4o | Standard implementation, code review | Medium |
| **$$$** | opus / o1 | Architecture, security audits, complex debugging | High |

### Cost Optimization Tips

- Start with $$ for most agents, upgrade to $$$ only when needed
- Use $ tier for repetitive tasks (formatting, simple validation)
- Reserve $$$ for decisions with high consequences (security, architecture)
- Monitor usage and adjust tiers based on actual quality differences

## Customizing the Transit Protocol

The transit directory is a simple filesystem message bus. Customize it by:

### Adding New Message Types

Define new transit file types for your workflow:

```
transit/deploy-{env}-{date}.md     # Deployment requests
transit/alert-{component}-{date}.md  # Alert notifications
transit/metric-{date}.md           # Performance metrics
```

### Adding Cleanup Automation

Transit files can accumulate. Add a cleanup script:

```bash
# Remove transit files older than 7 days
find PTS-PIPELINE/transit/ -name "*.md" -mtime +7 -delete
```

## Project-Specific CLAUDE.md

The template `PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md` has placeholder sections.
Fill in your project specifics:

1. Replace `{project-name}` with your project name
2. Fill in the Architecture table with your components
3. Add your actual build commands
4. Define your naming conventions
5. List your key documentation references

## Multi-Project Setup

If you manage multiple repositories, each gets its own PTS-PIPELINE copy. However,
you can share the Corporate directory across repos:

```bash
# Create a shared corporate directory
mkdir ~/pts-corporate
cp -r PTS-PIPELINE/Corporate/* ~/pts-corporate/

# Symlink from each repo
ln -s ~/pts-corporate PTS-PIPELINE/Corporate
```

This gives all repos the same agent definitions while allowing per-repo
tool configurations and transit directories.
