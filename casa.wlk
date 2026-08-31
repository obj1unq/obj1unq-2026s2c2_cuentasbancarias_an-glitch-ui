// ============================ CASA ==========================
object casa {
    var cuentaPpal = cuentaCorriente
    var gastoMensual = 0
    var viveres = 0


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

    method depositar(monto) {
        cuentaPpal.depositar(monto)
    }

    method cambioDeMes() {
        gastoMensual = 0
    }

    method validarExtraccionDe(cant) = cuentaPpal.saldo() >= cant

    method comprarViveres() {
        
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







