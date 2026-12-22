import { Controller } from "@hotwired/stimulus";

const SITE = "editor";

const errorFingerprint = (errorDetails) => {
  if (!errorDetails?.type) {
    return null;
  }

  const description = (errorDetails.description ?? errorDetails.message ?? "")
    .trim()
    .replace(/\s+/g, " ");
  return `${errorDetails.type}|${errorDetails.file ?? ""}|${errorDetails.line ?? ""}|${description}`;
};

export default class extends Controller {
  static values = {
    apiUrl: String,
    authKey: String,
  };

  connect() {
    document.addEventListener("editor-runStarted", this.runStarted);
    document.addEventListener("editor-runCompleted", this.runCompleted);
    document.addEventListener("editor-aiHintRequested", this.aiHintRequested);
    document.addEventListener(
      "editor-aiHintTurnOffLinkClicked",
      this.aiHintTurnOffLinkClicked,
    );
    document.addEventListener(
      "editor-aiHintLearnMoreLinkClicked",
      this.aiHintLearnMoreLinkClicked,
    );
    document.addEventListener("editor-aiHintToggled", this.aiHintToggled);
  }

  runStarted = ({ detail }) => {
    this.send("Project - Ran code", this.runProperties(detail));
  };

  runCompleted = ({ detail }) => {
    if (!detail) {
      return;
    }

    const properties = this.runProperties(detail);
    if (properties.project_type !== "python") {
      return;
    }

    const fingerprint = detail.isErrorFree
      ? null
      : errorFingerprint(detail.errorDetails);
    this.send("Project - Run completed", {
      ...properties,
      ...(fingerprint && {
        error: {
          error_fingerprint: fingerprint,
          error_style: detail.friendlyErrorShown ? "friendly" : "generic",
          ai_hint_offered: Boolean(detail.aiHintOffered),
        },
      }),
    });
  };

  aiHintRequested = ({ detail }) => {
    const { projectIdentifier, errorDetails, outcome } = detail ?? {};
    this.send("AI hint - Requested", {
      project_identifier: projectIdentifier,
      outcome,
      ...this.errorProperties(errorDetails),
    });
  };

  aiHintTurnOffLinkClicked = ({ detail }) => {
    const { projectIdentifier, errorDetails } = detail ?? {};
    this.send("AI hint - Turn off link clicked", {
      project_identifier: projectIdentifier,
      ...this.errorProperties(errorDetails),
    });
  };

  aiHintLearnMoreLinkClicked = ({ detail }) => {
    const { projectIdentifier, source } = detail ?? {};
    this.send("AI hint - Learn more link clicked", {
      project_identifier: projectIdentifier,
      source,
    });
  };

  aiHintToggled = ({ detail }) => {
    const { projectIdentifier, enabled } = detail ?? {};
    this.send("AI hint - Toggled", {
      project_identifier: projectIdentifier,
      enabled,
    });
  };

  runProperties(detail) {
    return {
      site: SITE,
      project_type: detail?.projectType,
      project_identifier: detail?.projectIdentifier,
    };
  }

  errorProperties(errorDetails) {
    const fingerprint = errorFingerprint(errorDetails);
    return fingerprint ? { error: { error_fingerprint: fingerprint } } : {};
  }

  accessToken() {
    return JSON.parse(localStorage.getItem(this.authKeyValue))?.access_token;
  }

  send(name, properties) {
    fetch(`${this.apiUrlValue}/api/events`, {
      method: "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Authorization: this.accessToken(),
      },
      body: JSON.stringify({ event: { name, properties } }),
    }).catch(() => {});
  }
}
