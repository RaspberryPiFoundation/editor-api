import { Controller } from "@hotwired/stimulus";

const SAVE_TIMEOUT_MS = 10_000;

export default class extends Controller {
  static targets = ["editor", "logInForm", "returnTo"];
  static values = { projectsPath: String };

  showRemix({ detail: identifier }) {
    const projectPath = `${this.projectsPathValue}/${identifier}`;
    if (window.location.pathname === projectPath) {
      return;
    }

    this.editorTarget.setAttribute("identifier", identifier);
    history.pushState(null, "", projectPath);
  }

  showProjectInUrl() {
    const identifier = window.location.pathname.slice(
      this.projectsPathValue.length + 1,
    );
    this.editorTarget.setAttribute("identifier", identifier);
  }

  async showProjects() {
    await this.saveChanges();
    window.location.assign(this.projectsPathValue);
  }

  async followLink(event) {
    const link = event
      .composedPath()
      .find((element) => element instanceof HTMLAnchorElement);
    if (
      !link ||
      event.defaultPrevented ||
      event.button !== 0 ||
      event.metaKey ||
      event.ctrlKey ||
      event.shiftKey ||
      event.altKey ||
      link.target === "_blank" ||
      link.origin !== window.location.origin ||
      link.pathname === window.location.pathname ||
      !this.editorTarget.shouldFlushBeforeNavigation
    ) {
      return;
    }

    event.preventDefault();
    await this.saveChanges();
    window.location.assign(link.href);
  }

  saveChanges() {
    if (!this.editorTarget.shouldFlushBeforeNavigation) {
      return Promise.resolve();
    }

    return Promise.race([
      Promise.resolve()
        .then(() => this.editorTarget.flushPendingAutoSave())
        .catch(() => {}),
      new Promise((resolve) => setTimeout(resolve, SAVE_TIMEOUT_MS)),
    ]);
  }

  logIn() {
    if (!this.hasLogInFormTarget) {
      return;
    }

    window.plausible("Login button");
    localStorage.setItem("awaitingSave", "true");
    this.returnToTarget.value = window.location.pathname;
    this.logInFormTarget.requestSubmit();
  }
}
