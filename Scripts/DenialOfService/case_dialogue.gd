extends RefCounted
## Lines from the DoS script, in scene order.

const WITNESS_OPEN := [
	["You", "Witness, provide your name and occupation."],
	["Waites", "Paige Waites, I am the record keeper at Data Corp."],
	["You", "Ms. Waites, what happened at your counter last evening?"],
	["Waites", "The auditor, Verti Frye, came in to request the log for item exhibit 42. The judge had given them until 4:35 to bring it upstairs?"],
	["You", "What was item exhibit 42?"],
	["Waites", "The item is a pocket watch from a scene with a seal of 403 marked on the bag. The very next day when brought back into the court room, the seal was 404."],
	["You", "Is there a reason the seal would be changed?"],
	["Waites", "For sure, for example if the bag is broken the item would be placed into a new bag with a new seal. Whoever does that should note down the old number, the new one, and the reason. That was Frye’s reason to check it."],
	["You", "Were they able to get the log?"],
	["Waites", "No. They came to my counter at 4:25. I checked their ID and put the request in. Usually the file comes up before they're done signing the pickup slip. This time we both just stood there looking at \"Waiting.\""],
	["Wrong", "Was Mr. Database at his desk?"],
	["Waites", "Yes. He asked me to give him a hand. His chair wouldn't move because the request printer had fed a roll of paper right under the wheel."],
	["You", "What gets printed on that roll?"],
	["Waites", "One ticket per database request. It gives you the time, the desk it came from, and the record they asked for. I tore off the bit under his chair. Receipt 44. I checked a ticket further down. Receipt 44 again."],
	["You", "What was on receipt 44?"],
	["Waites", "An eight-dollar rubber stamp for the evidence desk. It says \"RECEIVED.\""],
	["Judge", "And how many times did someone need to check what that stamp cost?"],
	["Waites", "Once would've done it. The intake desk requested it 612 times in ten minutes."],
]

const ROLL_ADMISSION := [
	["You", "The prosecution submits the Request Ticket Roll."],
	["Judge", "Accepted as evidence D-01."],
]

const WITNESS_QUEUE := [
	["You", "Could you tell what was happening to Frye's request while those tickets were coming in?"],
	["Waites", "I pulled up the queue. Every slot marked \"Processing\" had receipt 44 in it. Frye's log was still under \"Waiting.\" By then I had three other people at the counter asking where their files were."],
	["You", "Did you tell the intake clerk?"],
	["Waites", "Yes. Reed Quest was there. At 4:29, I took him an incident slip. I wrote that the court couldn't get the log for Exhibit 42 and asked him to stop the requests."],
	["You", "What did he say?"],
	["Waites", "Asked for my pen. Wrote \"Keep going until 4:35\" and signed it. He gave me the slip back. I had to go back for the pen."],
	["You", "What happened at 4:35?"],
	["Waites", "The receipt requests stopped. A few seconds later the log came up. I called out, \"Frye, I've got it.\" They'd already gone upstairs."],
	["Judge", "I remember. Frye handed me a signed pickup slip with nothing attached. I set the watch aside for the rest of the hearing."],
]

const SLIP_ADMISSION := [
	["You", "The prosecution also submits the Signed Incident Slip."],
	["Judge", "Accepted as evidence D-02."],
]

const PHOTO_ADMISSION := [
	["Wrong", "One more thing, Ms. Waites. Did you take this photograph at 4:28?"],
	["Waites", "Yes. That's the green tray beside Mr. Database's desk. I took it for my incident report."],
	["Wrong", "How many files are in that tray?"],
	["Waites", "None."],
	["Wrong", "An empty tray in the middle of all this supposed work. Your Honor, the defense submits the photograph."],
	["Judge", "Accepted as evidence D-03. Thank you, Ms. Waites. You may step down."],
]

const WITNESS_CLOSE := [
	["You", "(I should get a closer look at that label.)"],
]

const SUSPECT_OPEN := [
	["Wrong", "Mr. Quest, give the court your full name and occupation."],
	["Quest", "Reed Quest. Evidence intake clerk at Data Corp. When an exhibit comes in, I check the seal number and sign for the bag."],
	["Wrong", "Why were you looking up receipt 44?"],
	["Quest", "My supervisor asked what we paid for the stamp. I told her eight dollars. She said, \"Reed, I still need the receipt.\" So I pulled it up."],
	["You", "(Fair enough. That explains one ticket.)"],
	["Wrong", "Tell us what happened while Frye was at the records counter."],
]

const ASK_TO_EXAMINE := [
	["You", "Your Honor, I'd like to cross-examine Mr. Quest."],
	["Judge", "Go ahead."],
]

const TESTIMONY := [
	"I was working at the evidence intake desk.",
	"My supervisor wanted one copy of receipt 44. I put in one request.",
	"I could see the green tray from my chair. It was empty, so there wasn't any work waiting.",
	"If somebody had told me the court was waiting on a record, I would've stopped right away.",
]

const UNCHALLENGED := "(Ms. Waites found him there. He even borrowed her pen. I think we can agree the man went to work.)"

const WRONG_EXHIBIT := "(That exhibit doesn't contradict this statement.)"

const ALREADY_RESOLVED := "(I've already questioned him on this.)"

const PRINTER_CHALLENGE := [
	["Wrong", "One question, Prosecutor. How do we know the printer didn't just print the same ticket over and over?"],
]

const ROLL_OBJECTION := [
	["You", "Objection!"],
	["You", "Mr. Quest, could you hold the first ticket on this roll?"],
	["Quest", "Sure. Receipt 44, intake desk."],
	["You", "Your Honor, what does the ticket nearest you say?"],
	["Judge", "Same receipt, same desk. Four minutes later down the receipt. . ."],
	["You", "Mr. Quest, do you still say you only put in one request?"],
]

const PHOTO_OBJECTION := [
	["You", "Objection!"],
	["You", "Mr. Quest, suppose I give you a form and you have ten more ahead of mine. Where does mine go?"],
	["Quest", "In my inbox with the others."],
	["You", "And when you've finished it?"],
	["Quest", "I stamp the copy and put it in the green tray for pickup."],
	["You", "Could you read the label in the defense's photograph?"],
	["Quest", "Completed requests."],
	["", ". . ."],
	["Quest", "That's my handwriting."],
	["Wrong", "You let me submit a picture of your own label?"],
	["Quest", "You only asked me if the tray was empty."],
]

const SLIP_OBJECTION := [
	["You", "Objection!"],
	["You", "Mr. Quest, read the first line of this slip for the court."],
	["Quest", "Court cannot retrieve custody log for Exhibit 42. Stop repeated requests?"],
	["You", "That was at 4:29. What did you write back?"],
	["Quest", "Keep going until 4:35."],
	["You", "Your signature?"],
	["Quest", "Yes."],
	["You", "Somebody did tell you, Mr. Quest. And when she did, you gave it another six minutes."],
]

# Keep these replies in the same order as the answers in the service table.
const FEEDBACK := {
	1: [
		"(Same desk. Same receipt. A different ticket each time.)",
		"(That would be quite an expense report. How many purchases are actually on receipt 44?)",
		"(I know which desk the requests came from- where on this roll does it say why they were sent?)",
	],
	2: [
		"(Who else saw it? So far the only person we've heard about is the auditor waiting for a copy.)",
		"(That would be quite an expense report. How many purchases are actually on receipt 44?)",
		"(By the time that file came through, the judge had already set the watch aside.)",
	],
	3: [
		"(Eight dollars tells me what the stamp cost. It doesn't tell me how often the desk asked for the receipt.)",
		"(There. A request at 4:26. Another at 4:31. Those are separate entries from his desk.)",
		"(That explains why his chair wouldn't move. I should read what's on the tickets.)",
	],
	4: [
		"(Frye spent ten minutes waiting for something to show up in that tray. The photo fits their account.)",
		"(The photo was taken at 4:28. Frye was still downstairs.)",
		"(I'd have to show it reached the tray in the first place. What does the label say?)",
	],
	5: [
		"(Every request was an ordinary receipt lookup. What did 612 of those lookups do to the other people waiting?)",
		"(He kept it busy long enough to cost Frye their hearing. That was all the time he needed.)",
		"(His supervisor asked him for the receipt. The issue here is what happened to everybody else's requests.)",
	],
}
