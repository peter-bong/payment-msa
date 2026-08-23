package com.kibong.paymentmonolithic

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class PaymentMonolithicApplication

fun main(args: Array<String>) {
    runApplication<PaymentMonolithicApplication>(*args)
}
