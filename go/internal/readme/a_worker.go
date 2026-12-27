package readme

import (
	"context"
	"fmt"
	"strings"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Counter is the worker that takes the highlighting jobs, and does them with
// engine. A program makes it once, when it starts, and gives it to each client
// it makes.
func Counter(engine api.Engine) (*xynolog.Worker, error) {
	var highlights api.MarkJobFilter
	highlights.JobType = api.MarkJobFilterJobTypeMark
	highlights.Params.Motivation = api.MotivationHighlighting
	var accepts api.JobFilter
	if err := accepts.From(highlights); err != nil {
		return nil, err
	}
	return xynolog.NewWorker([]api.JobFilter{accepts}, &engine, nil), nil
}

// Count is your work: read the resource, and say how many lines it has. A
// worker that annotates builds each api.Annotation it finds and commits them
// with job.Commit, stating the same instrument, before it completes.
func Count(ctx context.Context, client *xynolog.Client, job *xynolog.HeldMarkJob) (api.MarkJobResult, error) {
	var result api.MarkJobResult
	text, err := client.Browse.ResourceContent(ctx, job.ResourceId())
	if err != nil {
		return result, err
	}
	if err := job.Progress(ctx, api.JobProgress{Percentage: 50}); err != nil {
		return result, err
	}
	err = result.From(api.MarkJobDone{Found: strings.Count(text, "\n")})
	return result, err
}

// Run does the jobs worker takes, one at a time, until ctx is done or client
// closes. Each end says what the work was done with.
func Run(ctx context.Context, client *xynolog.Client, worker *xynolog.Worker) error {
	provider := string(worker.Engine().Provider)
	instrument := []api.Instrument{{Name: worker.Engine().Model, Provider: &provider}}
	// Closing the claims stops the worker: a job it still holds is given back, and waits for somebody again.
	claims := client.Job.Claim(worker, nil)
	defer claims.Close()
	stop := context.AfterFunc(ctx, claims.Close)
	defer stop()
	// Each job the worker comes to hold, one at a time. The next is claimed when the end of this one is answered.
	for held, err := range claims.All() {
		if err != nil {
			fmt.Println("refused:", err)
			continue
		}
		// This worker takes mark jobs alone.
		job, marks := held.(*xynolog.HeldMarkJob)
		if !marks {
			continue
		}
		result, err := Count(ctx, client, job)
		var ended api.JobReply
		if err != nil {
			ended, err = job.Fail(ctx, err.Error(), api.JobFailure{}, &instrument)
		} else {
			ended, err = job.Complete(ctx, result, &instrument)
		}
		if err != nil {
			fmt.Println("the end was not taken:", err)
		} else if !ended.Accepted {
			fmt.Println("the attempt was over before its end was said")
		}
	}
	return ctx.Err()
}
