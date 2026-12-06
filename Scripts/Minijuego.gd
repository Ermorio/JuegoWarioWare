class_name Minijuego #Molde para lo minijuego, terminado es para saber si ha terminado el minijuego
# y velocidad es la velocidad del minijuego
extends Control

signal terminado(success: bool)

var velocidad: float = 1.0
