import { notebookReply } from "./notebook.ts";

Deno.test("a notebook reply can only display an entire reviewed card", () => {
  const { text } = notebookReply(" decide\n");
  if (!text.includes("semáforo") || !text.endsWith("?")) throw Error(text);
  for (const raw of ["", "int main() {}", "decide\nsolution", "__proto__", "constructor"]) {
    if (notebookReply(raw).concept !== "ask") throw Error("Unrecognized reply was displayed");
  }
});
