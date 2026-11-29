## Agent Sandbox with Docker

1. Copy this directory (`sandbox`) to your project directory, `project/.sandbox` for example.
2. Under `project/.sandbox`, run `docker compose up -d` to spin up the sandbox.
3. Run `docker exec -it agent-sandbox <command>` to access the sandbox.
    - `<command>` may be `claude`, `bash` or other commands
