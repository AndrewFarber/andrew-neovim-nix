import { describe, expect, it } from "vitest";
import { English, welcome } from "./greet";

function makeGreeting(): string {
  return welcome(new English(), "b");
}

describe("welcome", () => {
  it("greets in english", () => {
    expect(welcome(new English(), "a")).toBe("Hello a");
  });

  it("works via a helper", () => {
    expect(makeGreeting()).toBe("Hello b");
  });
});

it("is unrelated", () => {
  expect(1 + 1).toBe(2);
});
