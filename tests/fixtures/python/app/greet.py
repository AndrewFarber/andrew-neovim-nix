from typing import Protocol


class Greeter(Protocol):
    def greet(self, name: str) -> str: ...


class English(Greeter):
    def greet(self, name: str) -> str:
        return f"Hello {name}"


class French:  # structural only, no inheritance
    def greet(self, name: str) -> str:
        return f"Bonjour {name}"


def welcome(g: Greeter, name: str) -> str:
    return g.greet(name)
