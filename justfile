help:
    @just --list

run-elixir year day:
    cd {{year}}/day{{day}} && elixir main.exs

run-zig year day:
    cd {{year}}/day{{day}} && zig run main.zig
