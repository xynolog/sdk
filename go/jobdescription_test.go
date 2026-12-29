package xynolog_test

// What a job was asked to do, as JobDescription reads it from the job.

import (
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

func TestWhatAJobWasAskedToDoIsReadFromItByItsTypeHoweverItStands(t *testing.T) {
	for _, status := range []string{"pending", "running", "complete", "failed", "cancelled"} {
		t.Run(status, func(t *testing.T) {
			askedOf := func(jobType string, params js) (xynolog.JobRequest, error) {
				job := jobAt("job-1", status, 1, nil)
				job["metadata"].(js)["type"] = jobType
				// The resource, and the annotation a resource is generated for, are what the dispatcher says beside what was asked.
				job["params"] = merged(js{"resourceId": "res-1", "annotationId": "ann-7"}, params)
				return xynolog.JobDescription(readAs[api.Job](t, job))
			}

			highlighting := js{"motivation": "highlighting", "density": 5}
			if asked, err := askedOf("mark", highlighting); err != nil || asked.Mark == nil || asked.Yield != nil {
				t.Errorf("a mark job is described as %+v, %v", asked, err)
			} else {
				sameOnTheWire(t, "the mark job's description", asked.Mark, highlighting)
			}
			for what, params := range map[string]js{
				"a resource":    {"yields": "resource", "title": "A summary", "storageUri": "file://summary.md"},
				"anchored text": {"yields": "anchored-text", "mediaType": "application/pdf"},
			} {
				if asked, err := askedOf("yield", params); err != nil || asked.Yield == nil || asked.Mark != nil {
					t.Errorf("a job that yields %s is described as %+v, %v", what, asked, err)
				} else {
					sameOnTheWire(t, "the description of a job that yields "+what, asked.Yield, params)
				}
			}

			// Params that are not its type's are refused by their first fault.
			for fault, c := range map[string]struct {
				jobType string
				params  js
			}{
				"its `density` is malformed": {"mark", js{"motivation": "highlighting", "density": "many"}},
				"it has no `storageUri`":     {"yield", js{"yields": "resource", "title": "A summary"}},
			} {
				if asked, err := askedOf(c.jobType, c.params); err == nil || !strings.Contains(err.Error(), fault) {
					t.Errorf("the params %v are described as %+v, %v, want the fault %q", c.params, asked, err, fault)
				}
			}
		})
	}
}
