import { Router } from "express";
import * as dispositivoController from "../controllers/dispositivoController.js";
import { exigirLogin } from "../middleware/autenticacao.js";

const router = Router();
router.post("/", exigirLogin, dispositivoController.registar);
router.delete("/", exigirLogin, dispositivoController.remover);
export default router;
