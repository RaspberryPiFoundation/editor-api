import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["editor"];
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

  showProjects() {
    window.location.assign(this.projectsPathValue);
  }
}
