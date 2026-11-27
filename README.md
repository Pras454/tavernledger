# Tavern Ledger

Tavern Ledger is a tiny on-chain quest board for communities, built as a Gno realm for the Gnome Tavern Hackathon.

A quest creator opens a task with a point reward. Another builder claims the quest, submits proof, and receives the points only after the creator approves the work. The realm renders the quest list and leaderboard directly from on-chain state.

## Live deployment

- Testnet: Onyx (`onyx-1`)
- Realm: `gno.land/r/g14rtgrrgujpwk3rpnnusy84h5yehs6539n0q9jh/tavernledger`
- Deployment link: https://latest.testnets.gno.land/r/g14rtgrrgujpwk3rpnnusy84h5yehs6539n0q9jh/tavernledger

## What it does

- `CreateQuest(title, description, reward)` opens a quest.
- `ClaimQuest(id)` lets a different address claim an open quest.
- `SubmitProof(id, proof)` records a proof link or short note from the hunter.
- `ApproveQuest(id)` awards the quest points to the hunter.
- `RejectQuest(id)` sends a submitted quest back to claimed status so the hunter can resubmit.
- `CancelQuest(id)` cancels an open quest.
- `GetQuest(id)`, `QuestCount()`, and `PointsOf(address)` expose read-only state.
- `Render(path)` shows the quest board and leaderboard.

The creator cannot claim their own quest, only the hunter can submit proof, and only the creator can approve, reject, or cancel. Points are non-transferable reputation points inside the realm.

## Run tests

```sh
export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT=/path/to/gno
gno test . -v
```

## Deploy

```sh
gnokey maketx addpkg \
  -pkgpath "gno.land/r/g14rtgrrgujpwk3rpnnusy84h5yehs6539n0q9jh/tavernledger" \
  -pkgdir . \
  -gas-fee 5000ugnot \
  -gas-wanted 5000000 \
  -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  tavernledger
```

## Demo

TODO: add demo video link after recording.

## License

MIT
