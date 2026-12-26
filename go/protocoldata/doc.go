// Package protocoldata reads Protocol's printed tree, laid at the root a
// caller names, into the Go SDK's types: each table as its schema's type
// (package api's where api has one, else this package's, written from the
// table's model), each schema by its $id, each OpenAPI document and each
// suite of the conformance corpus as its JSON. Tables and SchemaIDs list
// what it has.
//
// It reads Protocol when a loader is called, as a test does; a program that
// calls none reads nothing of Protocol's. A file that is not where the model
// says, or that does not read as its type, panics: no test can go on from a
// tree not laid as Protocol prints it.
//
// It is a module of its own, for tests: the SDK's packages import none of it.
package protocoldata
