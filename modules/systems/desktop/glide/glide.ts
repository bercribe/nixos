/// <reference path="./glide.d.ts" />

type Cmd = Parameters<typeof glide.excmds.execute>[0];

// Glide uses some of these keys for text editing, so keep that inside inputs
function dual(key: string, page: Cmd | (() => unknown), edit: Cmd) {
    glide.keymaps.set("normal", key, async () => {
        if (await glide.ctx.is_editing()) await glide.excmds.execute(edit);
        else if (typeof page === "function") await page();
        else await glide.excmds.execute(page);
    });
}

glide.keymaps.set("normal", ";", "keys :");

glide.keymaps.set(
    "command",
    "<c-j>",
    "commandline_focus_next",
);
glide.keymaps.set(
    "command",
    "<c-k>",
    "commandline_focus_back",
);

// scrolling, reload, tabs
dual("d", "scroll_half_page_down", "mode_change op-pending --operator=d");
dual("u", "scroll_half_page_up", "undo");
dual("r", "reload", "r");
dual("x", "tab_close", "motion x");
dual("X", "tab_reopen", "motion X");
glide.keymaps.set("normal", "t", "tab_new");
glide.keymaps.set("normal", "J", "tab_prev");
glide.keymaps.set("normal", "K", "tab_next");
glide.keymaps.set("normal", "gT", "tab_prev");
glide.keymaps.set("normal", "gt", "tab_next");

// history
glide.keymaps.set("normal", "H", "back");
glide.keymaps.set("normal", "L", "forward");

// URL bar and tab search
dual("o", () => glide.keys.send("<C-l>", { skip_mappings: true }), "motion o");
glide.keymaps.set("normal", "T", "commandline_show tab ");

// find
glide.keymaps.set("normal", "/", () => glide.findbar.open({ query: "" }));
glide.keymaps.set("normal", "n", () => glide.findbar.next_match());
glide.keymaps.set("normal", "N", () => glide.findbar.previous_match());
glide.keymaps.set("insert", "<CR>", async () => {
    if (glide.findbar.is_focused()) await glide.excmds.execute("mode_change normal");
    else await glide.keys.send("<CR>", { skip_mappings: true });
});

// open clipboard URL
async function clipboardUrl() {
    const text = (await navigator.clipboard.readText()).trim();
    return text.includes("://") ? text : `https://${text}`;
}
glide.keymaps.set("normal", "p", async ({ tab_id }) => {
    await browser.tabs.update(tab_id, { url: await clipboardUrl() });
});
glide.keymaps.set("normal", "P", async () => {
    await browser.tabs.create({ url: await clipboardUrl() });
});

// tab management
async function tabs() {
    const all = await browser.tabs.query({ currentWindow: true });
    return all.sort((a, b) => a.index - b.index);
}
glide.keymaps.set("normal", "g0", async () => {
    await browser.tabs.update((await tabs())[0]!.id!, { active: true });
});
glide.keymaps.set("normal", "g$", async () => {
    await browser.tabs.update((await tabs()).at(-1)!.id!, { active: true });
});
dual("^", async () => {
    const recent = (await tabs()).sort((a, b) => b.lastAccessed! - a.lastAccessed!);
    if (recent[1]) await browser.tabs.update(recent[1].id!, { active: true });
}, "motion ^");

async function moveTab(offset: number) {
    const tab = await glide.tabs.active();
    await browser.tabs.move(tab.id, { index: Math.max(0, tab.index + offset) });
}
glide.keymaps.set("normal", "<<", () => moveTab(-1));
glide.keymaps.set("normal", ">>", () => moveTab(1));
glide.keymaps.set("normal", "W", async ({ tab_id }) => {
    await browser.windows.create({ tabId: tab_id });
});
glide.keymaps.set("normal", "<A-m>", async () => {
    const tab = await glide.tabs.active();
    await browser.tabs.update(tab.id, { muted: !tab.mutedInfo?.muted });
});

// C-w backspace
glide.keymaps.set(["normal", "insert", "command"], "<C-w>", () =>
    glide.keys.send("<C-BS>", { skip_mappings: true }));

async function bookmarkPicker(newTab: boolean) {
    const bookmarks = await browser.bookmarks.getRecent(10);
    glide.commandline.show({
        title: "bookmarks",
        options: bookmarks.map((bookmark) => ({
            label: bookmark.title,
            async execute() {
                const tab = await glide.tabs.get_first({
                    url: bookmark.url,
                });
                if (tab) {
                    await browser.tabs.update(tab.id, {
                        active: true,
                    });
                } else if (newTab) {
                    await browser.tabs.create({
                        active: true,
                        url: bookmark.url,
                    });
                } else {
                    const tab = await glide.tabs.active();
                    await browser.tabs.update(tab.id, { url: bookmark.url });
                }
            },
        })),
    });
}
glide.keymaps.set("normal", "<leader>b", async () => {
    bookmarkPicker(false);
}, { description: "Open the bookmarks picker" });
glide.keymaps.set("normal", "<leader>B", async () => {
    bookmarkPicker(true);
}, { description: "Open the bookmarks picker in a new tab" });
