export interface Greeter {
  greet(name: string): string;
}

export class English implements Greeter {
  greet(name: string): string {
    return `Hello ${name}`;
  }
}

export function welcome(g: Greeter, name: string): string {
  return g.greet(name);
}
