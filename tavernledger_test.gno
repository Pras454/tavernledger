package tavernledger

import (
	"crypto/bech32"
	"testing"
)

var (
	alice = testAddress("alice")
	bob   = testAddress("bob")
	carol = testAddress("carol")
)

func testAddress(name string) address {
	addr := []byte("____________________")
	copy(addr[:], name)
	converted, err := bech32.ConvertBits(addr, 8, 5, true)
	if err != nil {
		panic(err)
	}
	enc, err := bech32.Encode("g", converted)
	if err != nil {
		panic(err)
	}
	return address(enc)
}

func resetState() {
	quests = []Quest{}
	points = map[address]int{}
	players = []address{}
}

func equalInt(t *testing.T, want int, got int) {
	if want != got {
		t.Fatalf("want %d, got %d", want, got)
	}
}

func equalBool(t *testing.T, want bool, got bool) {
	if want != got {
		t.Fatalf("want %t, got %t", want, got)
	}
}

func TestQuestLifecycle(cur realm, t *testing.T) {
	resetState()

	testing.SetRealm(testing.NewUserRealm(alice))
	id := CreateQuest(cross(cur), "Write a realm guide", "Explain how to deploy a realm", 50)
	equalInt(t, 1, id)
	equalInt(t, 1, QuestCount())

	testing.SetRealm(testing.NewUserRealm(bob))
	claimed := ClaimQuest(cross(cur), id)
	equalBool(t, true, claimed)
	submitted := SubmitProof(cross(cur), id, "https://example.com/proof")
	equalBool(t, true, submitted)

	testing.SetRealm(testing.NewUserRealm(alice))
	approved := ApproveQuest(cross(cur), id)
	equalBool(t, true, approved)
	equalInt(t, 50, PointsOf(bob))
	equalInt(t, 0, PointsOf(alice))
}

func TestRejectAllowsResubmit(cur realm, t *testing.T) {
	resetState()

	testing.SetRealm(testing.NewUserRealm(alice))
	id := CreateQuest(cross(cur), "Test a faucet flow", "Show the balance before and after", 25)

	testing.SetRealm(testing.NewUserRealm(carol))
	ClaimQuest(cross(cur), id)
	SubmitProof(cross(cur), id, "first proof")

	testing.SetRealm(testing.NewUserRealm(alice))
	rejected := RejectQuest(cross(cur), id)
	equalBool(t, true, rejected)
	equalInt(t, 0, PointsOf(carol))

	testing.SetRealm(testing.NewUserRealm(carol))
	SubmitProof(cross(cur), id, "better proof")

	testing.SetRealm(testing.NewUserRealm(alice))
	ApproveQuest(cross(cur), id)
	equalInt(t, 25, PointsOf(carol))
}

func TestRenderShowsQuestAndLeaderboard(cur realm, t *testing.T) {
	resetState()

	testing.SetRealm(testing.NewUserRealm(alice))
	id := CreateQuest(cross(cur), "Ship a demo", "Record a short walkthrough", 10)

	testing.SetRealm(testing.NewUserRealm(bob))
	ClaimQuest(cross(cur), id)
	SubmitProof(cross(cur), id, "demo proof")

	testing.SetRealm(testing.NewUserRealm(alice))
	ApproveQuest(cross(cur), id)

	out := Render("")
	equalBool(t, true, contains(out, "Tavern Ledger"))
	equalBool(t, true, contains(out, "Ship a demo"))
	equalBool(t, true, contains(out, "10 points"))
}

func contains(s string, part string) bool {
	if len(part) == 0 {
		return true
	}
	for i := 0; i+len(part) <= len(s); i++ {
		if s[i:i+len(part)] == part {
			return true
		}
	}
	return false
}
