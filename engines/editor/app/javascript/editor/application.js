import { Turbo } from "@hotwired/turbo-rails";
import { Application } from "@hotwired/stimulus";
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading";
import ModalComponentController from "controllers/design_system/modal_component_controller";

Turbo.session.drive = false;

const application = Application.start();
eagerLoadControllersFrom("editor/controllers", application);
application.register("design-system--modal-component", ModalComponentController);
