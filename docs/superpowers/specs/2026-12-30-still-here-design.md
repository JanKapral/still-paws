# Still Here: Local Pet Memorial Journal

## Intent

Build a Flutter mobile app that helps people keep memories of pets who have
died. The Figma design frames the experience as a quiet, private garden to
visit a pet's memorial, read keepsakes, and leave a flower.

**Design source:** [Figma mobile screens](https://www.figma.com/design/L4Z8Z4xMzCHJSBTaH9OgPz/Untitled?node-id=0-1&p=f&t=A7e05ZGIgu727d5v-0)

## Goals

- Recreate the visual language and four core screens in the supplied Figma:
  The garden, a pet memorial, its memory book, and the flower tribute
  confirmation.
- Let a person create and edit multiple pet memorials and text memories.
- Save memorials and memories on the device so they are still there after the
  app is closed and reopened.
- Keep the experience calm, private, and usable on iOS and Android phones.

## Non-goals and anti-goals

- No accounts, cloud service, cross-device sync, public profiles, or social
  features.
- No photo or video attachments in this first version; the Figma's artwork is
  decorative rather than user content.
- Do not pre-populate a new user's journal with Maple as if Maple were their
  pet. Use Maple as design/sample content only; first launch should invite the
  person to add a memorial.
- Do not send journal content or usage analytics over the network.

## Approaches considered

1. **Faithful prototype:** implement the four Figma screens with Maple's sample
   content and navigation. This is the quickest visual reproduction, but
   doesn't let people keep their own memories.
2. **Local memory journal (chosen):** use the Figma screens as the visual
   foundation, add simple memorial and memory forms, and persist the user's
   text locally. This supports the stated purpose without adding accounts or a
   backend.
3. **Connected journal:** add accounts and cloud sync. That would enable
   backup and multi-device access, but introduces service, privacy, and
   account decisions not present in the request or design.

## Experience and behavior

- **The garden:** show the user's memorials, using the supplied woodland
  illustration and warm cream, forest-green, and terracotta palette. With no
  memorials yet, retain the garden's calm visual style and offer a clear
  “Add a memorial” action. Maple's data is not inserted into a real user's
  journal.
- **Add/edit memorial:** capture a pet's name, species or breed, optional
  birth/death dates, and an optional short remembrance. Keep required input
  minimal.
- **Memorial:** show the pet's memorial artwork, name, dates and remembrance.
  Provide “Leave a flower” and “Read memories” actions.
- **Flower confirmation:** show the Figma's daisy tribute and a return-to-
  garden action. This is a local visual acknowledgement, not a public post or
  persistent flower count.
- **Memory book:** list a pet's memories, with a way to add, edit, and delete
  entries. Each entry has a title, date, and text. The supplied two Maple
  keepsakes may be used for previews or tests, not as user data.
- Memorial and memory deletion must ask for confirmation before removing
  locally saved content.
- Keep controls accessible and layouts adaptive to phone sizes; the reference
  frames are 390 × 844 px.

## Constraints and privacy

- Start from the currently empty repository and create a Flutter iOS/Android
  project.
- Persist data only on the device; do not require network access or sign-in.
- Use the supplied Figma as the source for layout, copy, colors, typography,
  and decorative artwork. Any implementation-specific library or local
  storage format is a builder decision.
- Flutter tooling is not currently installed in this environment, which may
  limit build and device validation unless it becomes available.

## Success checks

- The four reference screens and their transitions are recognizable in the
  Flutter app.
- A user can add, edit, and delete a memorial and its memories.
- Entries survive closing and reopening the app, and deleting a memorial
  cannot silently leave its memories behind.
- A first-time user sees an empty, welcoming garden rather than a fabricated
  pet history.
