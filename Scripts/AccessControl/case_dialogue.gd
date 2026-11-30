extends RefCounted
## Access Control witness and cross-examination dialogue.

const WITNESS_OPEN := [
	["You", "Witness, please state your full name and profession to the court."],
	["Strator", "Hello, my name is Dan Strator, I am a database Administrator for Database Corp."],
	["You", "Witness Strator, please walk us through what happened on the night of the incident."],
	["Strator", "My boss, Mr. Database, had told me he had noticed some irregularities in the database activity logs."],
	["Strator", "When I was reviewing them I noticed that several confidential records had been accessed and modified by an employee account."],
	["You", "Interesting, you said an employee's account? Do you happen to know whose account it was?"],
	["Strator", "I do, the account belonged to Dayton Attaquer."],
	["You", "And you are certain that he was the one accessing these records?"],
	["Strator", "Yes, the logs recorded that it was his account performing the actions. I thought that the activity was unusual, considering the records he had accessed."],
	["You", "What made you think the activity was unusual?"],
	["Strator", "Mr. Attaquer was accessing confidential information that was not necessary for his position. He was also deleting and modifying several records."],
	["You", "How was Mr. Attaquer able to access these records in the first place?"],
	["Strator", "He had access because his account had administrative permissions. Somehow he had been given more permissions than were necessary for his job."],
	["You", "And was there anything preventing Mr. Attaquer from using those permissions?"],
	["Strator", "There was not. No one properly reviewed his permissions, and there was very little control for what he used his permissions for."],
	["You", "I get it now, he was using his own account, but abusing permissions he was not supposed to have."],
	["Strator", "Exactly."],
]

const LOGS_ADMISSION := [
	["Strator", "I also found this account activity report showing the actions performed by Mr. Attaquer's account."],
	["You", "You found the database activity logs?"],
	["Strator", "Yes. They show the confidential records he accessed, modified, and deleted."],
	["You", "The prosecution submits the database activity logs."],
	["Judge", "The court accepts the database activity logs as evidence T-01."],
]

const PERMS_CONTEXT := [
	["Strator", "I also found a report that showed all the permissions given to Mr. Attaquer's account."],
	["You", "A report of his permissions?"],
	["Strator", "It showed that he could modify, add, and delete records that had no connection to his job."],
	["You", "Was this because his job required those permissions?"],
	["Strator", "Not at all. His account should have been restricted to only the records necessary for his responsibilities."],
]

const PERMS_ADMISSION := [
	["You", "The prosecution submits the account permissions report."],
	["Judge", "The court accepts the account permissions report as evidence T-02."],
]

const WITNESS_CLOSE := [
	["You", "Thank you, Mr. Strator. That will be all for now."],
]

const SUSPECT_OPEN := [
	["Wrong", "My client has done nothing wrong! He was simply doing his job!"],
	["Judge", "Mr. Attaquer, if you would please explain yourself to the court."],
	["Attaquer", "I don't understand why I am being accused! I was just accessing the company database as I am allowed."],
	["Attaquer", "I have an account, I have permissions, and I used them! I don't see the problem with that."],
]

const ASK_TO_EXAMINE := [
	["You", "Your Honor, I would like to begin cross-examination."],
	["Judge", "Proceed, Prosecutor."],
]

const TESTIMONY := [
	"The only reason I accessed the records was for some information I needed for my job. What's so suspicious about that?",
	"And besides, I was allowed access to those records! It was the company that gave me those administrative permissions! It's not like I stole someone's account!",
	"Anyway, nobody was watching what I was doing! This company barely even checked its database activity. There is no way to prove that I was actually doing anything!",
]

const UNCHALLENGED := "(I should examine one of Mr. Attaquer's statements with the evidence.)"
const WRONG_EXHIBIT := "(Hold on, I don't think that this really relates to what the suspect was saying.)"
const ALREADY_RESOLVED := "(I've already questioned him on this statement.)"

const LOGS_OBJECTION := [
	["You", "Objection! These logs show that your account accessed and modified confidential records that were not necessary to your job."],
	["Attaquer", "W-Well, I only wanted to check something, is all. That's all!"],
]
const PERMS_OBJECTION := [
	["You", "Objection! Your account had administrative privileges that allowed you to access far more information than you needed!"],
	["Attaquer", "But they gave me those permissions! How was I supposed to know that I should not be using them?"],
]
const MONITOR_OBJECTION := [
	["You", "Objection! Your actions were recorded in the activity logs, Mr. Attaquer! You can't hide behind those permissions!"],
	["Attaquer", "Gah, you pesky prosecutor. How did you figure that out?"],
]

# Feedback order matches the three answer choices in the access database.
const FEEDBACK := {
	1: [
		"(So Mr. Attaquer was looking at files he had no business looking at!)",
		"(Ouch! The logs show that Mr. Attaquer had made modifications on his account.)",
	],
	2: [
		"(The Principle of Least Privilege says employees should only have the permissions necessary to perform their jobs.)",
		"(The problem is not naming conventions. It is that his account had too many permissions.)",
	],
	3: [
		"(That is not it. The logs definitely show him accessing the database.)",
		"(No, the logs show that a user modified the records.)",
		"(These logs clearly show Mr. Attaquer was modifying documents that he should not have access to.)",
	],
	4: [
		"(That isn't right. The problem is improper permissions, not encryption.)",
		"(The Principle of Least Privilege, of course. Employees should only have permissions necessary for their jobs.)",
		"(We need a principle for privileges, not a principle for keeping database information consistent.)",
	],
	5: [
		"(We don't want to give every employee administrative permissions.)",
		"(Allowing employees to manage their own permissions without supervision would leave the database vulnerable to abuse.)",
		"(That's exactly right! Permissions should be limited, regularly reviewed, and database activity monitored.)",
	],
}
