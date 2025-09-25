// Import and register all the controllers
import { application } from "./application";
import ChartsController from "./charts_controller";

// Register controllers
application.register("charts", ChartsController);

export { application };
