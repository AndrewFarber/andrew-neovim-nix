from app.greet import English, welcome


def make_greeting():
    return welcome(English(), "b")


def test_via_helper():
    assert make_greeting() == "Hello b"


class TestGrouped:
    def test_in_class(self):
        assert welcome(English(), "c") == "Hello c"


def test_unrelated():
    assert 1 + 1 == 2
