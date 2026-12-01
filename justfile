help:
    @just --list

run-elixir year day:
    cd {{year}}/day{{day}} && elixir main.exs
