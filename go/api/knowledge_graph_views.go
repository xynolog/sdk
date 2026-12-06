package api

import "fmt"

// GraphViews is what a knowledge graph says of its main resource, read off
// it flat: what the main resource is connected to, what cites it, and the
// entity types of the other annotations on it. Protocol's
// librarian/derive-views-cases.json holds the derivation.
type GraphViews struct {
	Connections        []GraphConnection `json:"connections"`
	CitedBy            []GraphCiter      `json:"citedBy"`
	CitedByCount       int               `json:"citedByCount"`
	SiblingEntityTypes []string          `json:"siblingEntityTypes"`
}

// GraphConnection is an edge out of the main resource that is no citation,
// as its target is named in the graph.
type GraphConnection struct {
	ResourceId    string   `json:"resourceId"`
	ResourceName  string   `json:"resourceName"`
	EntityTypes   []string `json:"entityTypes"`
	Bidirectional bool     `json:"bidirectional"`
}

// GraphCiter is a resource an annotation on which cites the main resource.
type GraphCiter struct {
	ResourceId   string `json:"resourceId"`
	ResourceName string `json:"resourceName"`
}

// graphNode is what DeriveViews reads of a node.
type graphNode struct {
	id          string
	label       string
	entityTypes *[]string
	annotation  bool
}

// DeriveViews is the views of graph's main resource, resource: its
// connections, what cites it, and the entity types of the annotations on it
// but annotation, the focal one, where it is given. It fails on a node it
// cannot read as a resource's or an annotation's. Protocol's
// librarian/derive-views-cases.json holds it.
func DeriveViews(graph KnowledgeGraph, resource ResourceId, annotation *AnnotationId) (GraphViews, error) {
	mainResource := resource.String()
	nodes := make([]graphNode, len(graph.Nodes))
	// An edge names its ends as text, of either kind of node: the nodes are
	// looked up by that text.
	nodeByID := make(map[string]graphNode, len(graph.Nodes))
	for i, item := range graph.Nodes {
		member, err := item.Member()
		if err != nil {
			return GraphViews{}, err
		}
		switch node := member.(type) {
		case GraphResourceNode:
			nodes[i] = graphNode{id: node.Id.String(), label: node.Label, entityTypes: node.EntityTypes}
		case GraphAnnotationNode:
			nodes[i] = graphNode{id: node.Id.String(), label: node.Label, entityTypes: node.EntityTypes, annotation: true}
		default:
			return GraphViews{}, fmt.Errorf("api: a knowledge graph node that is a %T", member)
		}
		nodeByID[nodes[i].id] = nodes[i]
	}
	// annotation id → the resource it lives on, from every edge before any is
	// read: a cites edge may come before the annotation-of edge that places
	// its annotation. Both derivations resolve through this, which keeps them
	// structural: a peer connection whose type happens to be named cites has
	// no annotation-of entry.
	annotationOf := make(map[string]string)
	for _, edge := range graph.Edges {
		if edge.Type == "annotation-of" {
			annotationOf[edge.Source] = edge.Target
		}
	}

	views := GraphViews{Connections: []GraphConnection{}, CitedBy: []GraphCiter{}, SiblingEntityTypes: []string{}}
	citing := make(map[string]bool)
	for _, edge := range graph.Edges {
		citer, cites := "", false
		if edge.Type == "cites" && edge.Target == mainResource {
			citer, cites = annotationOf[edge.Source]
		}
		if cites {
			if citing[citer] {
				continue
			}
			citing[citer] = true
			name := citer
			if node, ok := nodeByID[citer]; ok {
				name = node.label
			}
			views.CitedBy = append(views.CitedBy, GraphCiter{ResourceId: citer, ResourceName: name})
		} else if edge.Source == mainResource {
			connection := GraphConnection{ResourceId: edge.Target, ResourceName: edge.Target, EntityTypes: []string{}}
			if node, ok := nodeByID[edge.Target]; ok {
				connection.ResourceName = node.label
				if node.entityTypes != nil {
					connection.EntityTypes = listOf(*node.entityTypes)
				}
			}
			if edge.Bidirectional != nil {
				connection.Bidirectional = *edge.Bidirectional
			}
			views.Connections = append(views.Connections, connection)
		}
	}
	views.CitedByCount = len(views.CitedBy)

	stated := make(map[string]bool)
	for _, node := range nodes {
		if !node.annotation || (annotation != nil && node.id == annotation.String()) {
			continue
		}
		on, placed := annotationOf[node.id]
		if !placed || on != mainResource || node.entityTypes == nil {
			continue
		}
		for _, entityType := range *node.entityTypes {
			if !stated[entityType] {
				stated[entityType] = true
				views.SiblingEntityTypes = append(views.SiblingEntityTypes, entityType)
			}
		}
	}
	return views, nil
}
