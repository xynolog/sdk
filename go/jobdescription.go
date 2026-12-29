package xynolog

// What a job was asked to do, by its type.
//
// A job's params are what everybody is given of it: its resource, and what was
// asked, whose schema the job's type says. This reads them as that schema's,
// whoever asked for the job and however it stands. It reads the job alone, so
// of a job that makes a resource it gives what was asked for without the
// context it is made from, which only its holder is given.

import (
	"fmt"

	"github.com/xynolog/sdk/go/api"
)

// JobRequest is what a job was asked to do: one of the two is not nil, by the
// job's type.
type JobRequest struct {
	Mark  *api.MarkJobParams
	Yield *api.YieldJobRequest
}

// JobDescription is what job was asked to do. A job whose parameters are
// another type's is refused with their first fault; the queue takes no such
// job.
func JobDescription(job api.Job) (JobRequest, error) {
	state, err := job.Member()
	if err != nil {
		return JobRequest{}, err
	}
	metadata, params := partsOf(state)
	if metadata.Type == api.JobTypeMark {
		asked, err := paramsAs[api.MarkJobParams](metadata.Type, params)
		if err != nil {
			return JobRequest{}, err
		}
		return JobRequest{Mark: &asked}, nil
	}
	asked, err := paramsAs[api.YieldJobRequest](metadata.Type, params)
	if err != nil {
		return JobRequest{}, err
	}
	return JobRequest{Yield: &asked}, nil
}

// partsOf is what every job has, whatever its status. state is a member of
// api.Job, as its Member gives it.
func partsOf(state any) (api.JobMetadata, api.JobParams) {
	switch job := state.(type) {
	case api.JobPending:
		return job.Metadata, job.Params
	case api.JobRunning:
		return job.Metadata, job.Params
	case api.JobComplete:
		return job.Metadata, job.Params
	case api.JobFailed:
		return job.Metadata, job.Params
	case api.JobCancelled:
		return job.Metadata, job.Params
	default:
		panic(fmt.Sprintf("a Job is a %T", state))
	}
}
