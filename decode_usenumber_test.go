package json_test

import (
	"testing"

	"github.com/goccy/go-json"
)

// DecodeUseNumber keeps numbers in an interface{} as written, as Decoder.UseNumber does.
func TestDecodeUseNumber(t *testing.T) {
	var v map[string]any
	if err := json.UnmarshalWithOption([]byte(`{"a":18446744073709551615,"b":{"c":[1.50]}}`), &v, json.DecodeUseNumber()); err != nil {
		t.Fatal(err)
	}
	if n, ok := v["a"].(json.Number); !ok || n != "18446744073709551615" {
		t.Fatalf("a = %#v", v["a"])
	}
	if n, ok := v["b"].(map[string]any)["c"].([]any)[0].(json.Number); !ok || n != "1.50" {
		t.Fatalf("c = %#v", v["b"])
	}
	var f map[string]any
	if err := json.Unmarshal([]byte(`{"a":1}`), &f); err != nil {
		t.Fatal(err)
	}
	if _, ok := f["a"].(float64); !ok {
		t.Fatalf("without the option: %#v", f["a"])
	}
}
