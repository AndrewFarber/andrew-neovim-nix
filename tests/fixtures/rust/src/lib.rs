pub trait Greeter {
    fn greet(&self, name: &str) -> String;
}

pub struct English;

impl Greeter for English {
    fn greet(&self, name: &str) -> String {
        format!("Hello {name}")
    }
}

pub fn welcome(g: &dyn Greeter, name: &str) -> String {
    g.greet(name)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn make_greeting() -> String {
        welcome(&English, "b")
    }

    #[test]
    fn welcome_english() {
        assert_eq!(welcome(&English, "a"), "Hello a");
    }

    #[test]
    fn via_helper() {
        assert_eq!(make_greeting(), "Hello b");
    }

    #[test]
    fn unrelated() {
        assert_eq!(1 + 1, 2);
    }
}
