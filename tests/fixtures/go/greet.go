package greet

type Greeter interface {
	Greet(name string) string
}

type English struct{}

func (English) Greet(name string) string { return "Hello " + name }

func Welcome(g Greeter, name string) string {
	return g.Greet(name)
}
