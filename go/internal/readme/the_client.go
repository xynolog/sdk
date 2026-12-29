package readme

import (
	"context"
	"fmt"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Annotate reads a resource, has it highlighted, and directs attention to
// one of its annotations.
func Annotate(ctx context.Context, client *xynolog.Client, resource api.ResourceId, annotation api.AnnotationId) error {
	described, err := client.Browse.Resource(resource).Fresh(ctx) // a query, read once
	if err != nil {
		return err
	}
	text, err := client.Browse.ResourceContent(ctx, resource) // asked once, answered once
	if err != nil {
		return err
	}
	fmt.Println(described.Name, len(text))

	var highlighting api.MarkJobParams
	if err := highlighting.From(api.HighlightingJobParams{Motivation: api.HighlightingJobParamsMotivationHighlighting}); err != nil {
		return err
	}
	for job, err := range client.Mark.Delegate(resource, highlighting, nil).Events(ctx) { // a job, followed
		if err != nil {
			return err
		}
		state, err := job.Member()
		if err != nil {
			return err
		}
		switch at := state.(type) {
		case api.JobPending:
			fmt.Println("to have it stopped:", at.Metadata.Id) // what client.Job.Cancel names
		case api.JobRunning:
			fmt.Println("it is with", at.Holder)
		case api.JobComplete:
			fmt.Println("it was done at", at.CompletedAt)
		}
	}

	reached, err := client.Beckon.Attention(ctx, resource, &annotation) // a drive: how many the gateway reached, or nil
	if err != nil {
		return err
	}
	if err := client.Browse.Click(annotation, nil); err != nil { // a signal: this viewer's own, never sent
		return err
	}
	if reached != nil {
		fmt.Println(*reached)
	}
	return nil
}
