// The docs sidebar starts at the page you are on, not at the top. Moving between pages keeps
// your scroll position, as long as the current page's link is in view.

let position = null

export function placeDocsNav(nav = document.getElementById("docs-nav")) {
  const link = nav?.querySelector(".drawer-link.active")
  if (!link) return
  if (position !== null) nav.scrollTop = position

  const top = link.getBoundingClientRect().top - nav.getBoundingClientRect().top
  const inView = top >= 0 && top + link.offsetHeight <= nav.clientHeight
  if (position === null || !inView) {
    // Just under its group's title when it is the first; otherwise with a little room above.
    nav.scrollTop += top - 48
  }
  position = nav.scrollTop
}

export const DocsNav = {
  mounted() {
    placeDocsNav(this.el)
    this.el.addEventListener("scroll", () => (position = this.el.scrollTop), {passive: true})
  }
}
