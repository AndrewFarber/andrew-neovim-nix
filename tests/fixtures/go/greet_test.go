package greet

import "testing"

func makeGreeting() string { return Welcome(English{}, "b") }

func TestWelcome(t *testing.T) {
	if Welcome(English{}, "a") != "Hello a" {
		t.Fatal("wrong")
	}
}

func TestViaHelper(t *testing.T) {
	if makeGreeting() != "Hello b" {
		t.Fatal("wrong")
	}
}

func TestSub(t *testing.T) {
	t.Run("english", func(t *testing.T) {
		if Welcome(English{}, "c") != "Hello c" {
			t.Fatal("wrong")
		}
	})
}

func TestUnrelated(t *testing.T) {
	if 1+1 != 2 {
		t.Fatal("math")
	}
}
