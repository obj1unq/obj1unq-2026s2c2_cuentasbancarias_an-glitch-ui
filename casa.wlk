// ============================ CASA ==========================
object casa {
    var cuentaPpal = cuentaCorriente
    var gastoMensual = 0
    var viveres = 0
    var porReparar = 0
    var montoPorReparacion = 0
    var estrategia = estrategiaMinimoEIndispensable


    method cuenta(_cuenta) {
        cuentaPpal = _cuenta
    }

    method cuenta() = cuentaPpal

    //method gastar(cant) {
    //    gastoMensual += cant
    //}

    method gastoMensual() = gastoMensual

    method gastar(monto) {
        self.validarExtraccionDe(monto)    //puedeExtraer(cant)
        cuentaPpal.extraer(monto)
        //self.gastar(monto)
        gastoMensual += monto
    }

    method viveres() = viveres

    method depositar(monto) {
        cuentaPpal.depositar(monto)
    }

    method cambioDeMes() {
        gastoMensual = 0
        estrategia.activar()
    }

    method validarExtraccionDe(cant) = cuentaPpal.saldo() >= cant

    method comprarVivere(porcentaje, kalité) {
        self.validarCompraDeVivere(porcentaje)
        self.gastar(porcentaje * kalité)   // se hace el gasto
        self.viveres(porcentaje) // se aumenta la cantidad de viveres comprados
    }

    method viveres(cant) {
        viveres += cant
    }

    method hacerReparaciones() {
        self.gastar(montoPorReparacion)
        montoPorReparacion = 0
        porReparar = 0
    }

    method romper(costoPorReparacion) {
        porReparar += 1
        montoPorReparacion += costoPorReparacion
    }

    method porReparar() = porReparar

    method montoPorReparacion( _montoPorReparacion) {
        montoPorReparacion = _montoPorReparacion
    }

    method hayViveresSuficientes() = viveres >= 40
    method hayCosasPorReparar() = porReparar > 0
    method casaEnOrden() = not self.hayCosasPorReparar() && self.hayViveresSuficientes()

    method estrategia(_estrategia) {
        estrategia = _estrategia
    }

    method validarCompraDeVivere(porcentaje) {
        if(viveres + porcentaje > 100){
            self.error("No se puede comprar...")
        }
    }
}



// ============================= CUENTAS ===========================
object cuentaCorriente {
    var saldo = 0


    method extraer(monto) {
        //ya está hecha la validación arriba...
        saldo -= monto
    }

    method depositar(monto) {
        saldo += monto
    }

    method saldo() = saldo
}

object cuentaMantenimiento {
    var saldo = 0
    var costoPorOperacion = 0


    method extraer(monto) {
        saldo -= monto
    }

    method depositar(monto) {
        self.validarDepositoDe(monto)
        saldo += monto - costoPorOperacion
    }

    method saldo() = saldo

    method costoPorOperacion(_costoPorOperacion) {
        costoPorOperacion = _costoPorOperacion
    }

    method validarDepositoDe(cant) {
        if (cant <= costoPorOperacion){
            self.error("No es posible realizar este depósito...")
        }
    } 
}

object cuentaCombinada {
    var cuentaPrimaria = cuentaCorriente
    var cuentaSecundaria = cuentaMantenimiento


    method depositar(monto) {
        cuentaPrimaria.depositar(monto)
    }

    method extraer(monto) {
        self.validarExtraccionDe(monto)
        //cuentaPrimaria.extraer(cuentaPrimaria.saldo())
        //cuentaSecundaria.extraer()
        if(cuentaPrimaria.saldo() >= monto){
            cuentaPrimaria.extraer(monto)
        } else{
            cuentaSecundaria.extraer(monto-cuentaPrimaria.saldo())
            cuentaPrimaria.extraer(cuentaPrimaria.saldo())
        }
    }

    method saldo() = cuentaPrimaria.saldo().max(0) + cuentaSecundaria.saldo().max(0)

    method cuentaPrimaria(_cuenta) {
        cuentaPrimaria = _cuenta
    }

    method cuentaSecundaria(_cuenta) {
        cuentaSecundaria = _cuenta
    }

    method validarExtraccionDe(cant) { //para asegurarse de que haya suficiente $ entre las 2 cuentas...
        if(self.saldo() <= cant){
            self.error("No hay suficente saldo entre ambas cuentas para extraer:"+cant)
        }
    }
}


// =============== ESTRATEGIAS ================
object estrategiaMinimoEIndispensable {
    var calidad = 1   // ó 0¿¿
    var casaObjetivo = casa

    method activar() {
        if (!casaObjetivo.hayViveresSuficientes()) {
            if (40 - casaObjetivo.viveres() > 0) {
                casaObjetivo.comprarVivere(40 - casaObjetivo.viveres(), calidad)
            }
        }
    }

    method calidad(_calidad) {
        calidad = _calidad
    }

    method casaObjetivo(_casa) {
        casaObjetivo = _casa
    }
}

object estrategiaFull {
    var casaObjetivo = casa

    method activar() {
        if (casaObjetivo.casaEnOrden()) {
            if (casaObjetivo.viveres() < 100) {
                casaObjetivo.comprarVivere(100 - casaObjetivo.viveres(), 5)
            }
        } else {
            if (casaObjetivo.viveres() < 40) {
                casaObjetivo.comprarVivere(40 - casaObjetivo.viveres(), 5)
            } if (casaObjetivo.hayCosasPorReparar() &&
                    casaObjetivo.cuenta().saldo() >= casaObjetivo.montoPorReparacion()) {
                    casaObjetivo.hacerReparaciones()
            }
        }
    }

    method casaObjetivo(_casa) {
        casaObjetivo = _casa
    }
}


