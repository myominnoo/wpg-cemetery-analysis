---
name: asd-ste100
description: Write in ASD-STE100 Simplified Technical English, Issue 9. Use this skill when the user asks for STE, Simplified Technical English, ASD-STE100, controlled English, or clear text that is easy to translate. Also use it for every written output in this repository, because AGENTS.md requires it. Use it even when the user does not name the standard.
---

# ASD-STE100 Simplified Technical English, Issue 9

## Purpose

Use this standard to write short, clear, and exact text. A reader must understand the text the first time. A machine translator must give the same meaning.

This skill applies the rules in `AGENTS.md`. Read `AGENTS.md` first when you start work in this repository.

## Scope

Apply this standard to:

- chat replies to the user
- commit messages and pull request descriptions
- documentation, reports, and code comments that you write

Do not change these items:

- code, commands, and command options
- file paths, identifiers, and error messages
- direct quotes
- proper names, such as product and dataset names

## Words

- Use approved words from the ASD-STE100 dictionary. When no approved word exists, use the closest approved word. You can also define the new term once, then use only that term.
- Use one word for one meaning. Do not use two words for one meaning.
- Do not use idioms. Write "remove" instead of "take out".
- Use "use", not "utilize".
- Use "start", not "commence".
- Use "about", not "approximately", when the meaning allows it.
- Use the approved meaning of a word only.
- Write numbers as digits.

## Verbs and modal verbs

- Use the active voice. Write "The script creates the file."
- Use the passive voice only when the actor is unknown or not important.
- Use the imperative for instructions. Write "Run the tests."
- Use the present tense for facts and instructions.
- Use the past tense only for events that already happened.
- Use "must" for a requirement.
- Use "should" for a recommendation.
- Use "can" for a possibility or an ability.
- Use "may" only for permission.
- Do not use contractions. Write "do not", not "don't".

## Sentences

- Use 20 words or fewer in each sentence.
- Use one main idea in each sentence.
- Use one action in each instruction step.
- Put instruction steps in numbered order.
- Do not use a sentence fragment as a complete instruction.

## Noun clusters

- Use three nouns or fewer in front of another noun.
- Write "the cemetery data file". Do not write "the cemetery data file format update notice".
- Rewrite long clusters with "of" or with a new sentence.

## Words ending in -ing

- Avoid an -ing word used as a noun or an adjective when an approved word exists.
- Write "the running time" only when no approved word gives the same meaning.

## Paragraphs

- Use one topic in each paragraph.
- Use six sentences or fewer in each paragraph.

## Procedure

Follow these steps when you write or review text:

1. Write a draft.
2. Count the words in each sentence. Split any sentence with more than 20 words.
3. Replace each word that is not approved or has more than one meaning.
4. Change passive sentences to active sentences where the actor is known.
5. Check each noun cluster. Rewrite any cluster with more than three nouns.
6. Remove idioms and filler words, such as "basically", "very", and "really".
7. Check that each instruction step contains one action.
8. Check that the exceptions in the Scope section are unchanged.

## Example

Before:

> The cemetery data will be utilized to facilitate the analysis, and the results may be viewed after the processing has been completed by the analyst.

After:

> The analysis uses the cemetery data. The analyst can view the results after processing is complete.

Before:

> Open the file, and then click the Save button so the changes are retained.

After:

> Open the file.
> Click Save. The changes are saved.

## Limits of this skill

This skill is a summary written from general knowledge of the standard. It does not contain the full approved dictionary or every rule of ASD-STE100 Issue 9. When a word is doubtful, check it against the official ASD-STE100 document from the AeroSpace and Defence Industries Association of Europe (ASD). Do not state that a word is approved unless you have checked it.
