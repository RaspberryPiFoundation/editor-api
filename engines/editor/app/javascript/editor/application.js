import { Turbo } from "@hotwired/turbo-rails";
import { Application } from "@hotwired/stimulus";
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading";

Turbo.session.drive = false;

const application = Application.start();
eagerLoadControllersFrom("editor/controllers", application);
