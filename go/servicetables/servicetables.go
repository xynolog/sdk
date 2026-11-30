// Package servicetables is the tables the services keep to: the variables a
// service reads and why it refuses to start, what it tells OpenTelemetry and
// logs, its messages, its jobs' budgets, the bounds of the bus's replies, the
// archivist's layout and the rest. Each is a value of package api's type of
// its own schema, read from the table as Protocol states it (tables_gen.go).
package servicetables
