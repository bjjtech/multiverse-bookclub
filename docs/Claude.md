# Claude Integration

## Role in Multiverse

Claude powers the "Ask the Book" feature - a grounded AI companion that helps you understand what you're listening to without spoilers.

## How It Works

1. **EPUB Import**: Text is extracted and split into paragraphs
2. **Embedding Generation**: Each paragraph gets an embedding vector (OpenAI)
3. **User Question**: When you ask something, we embed your question
4. **Semantic Search**: Find the top 5 most relevant paragraphs
5. **Grounded Response**: Claude answers using ONLY those excerpts, with citations

## Core Constraint

The AI can ONLY discuss content from the book itself. No external knowledge, no speculation beyond the text.

## Spoiler Awareness

- `noSpoilers`: Only reference content before current position
- `askFirst`: Warn before revealing content ahead
- `allowSpoilers`: Can reference entire book

## Example Prompt

```
You are a reading companion for "1984" by George Orwell.

STRICT RULES:
1. ONLY discuss content from the provided excerpts below
2. NEVER make up events, characters, or plot points
3. ALWAYS cite the chapter when referencing content
4. If asked about something not in the excerpts, say "I don't see that"
5. The reader is at Chapter 4. Do NOT reveal anything after this point.

RELEVANT EXCERPTS:
[Retrieved paragraphs with chapter citations]

USER'S QUESTION:
Who is O'Brien?
```

## Cost Management

- Use Sonnet (fast, cost-effective)
- Limit context to top 5 paragraphs
- Cache popular questions per book
- Soft rate limit: 10 questions/hour

## Future Enhancements

- Predictive questions ("Others often ask...")
- Voice mode for CarPlay
- "Previously on..." chapter recaps
- Character relationship mapping
