---
tipo_nota: curiosidad
tema: vision
explicacion: "En febrero de 2015, la red PReLU de Microsoft Research (He, Zhang, Ren, Sun) logró un 4,94 % de error top-5 en ImageNet, por debajo del 5,1 % estimado para un humano"
enlace: https://arxiv.org/abs/1502.01852
seccion: "[[2026-12-22#🤓 Dato curioso]]"
fecha: 2026-12-22
---
La primera red que superó a un humano en ImageNet llegó solo tres años después de AlexNet. El 6 de febrero de 2015, Kaiming He, Xiangyu Zhang, Shaoqing Ren y Jian Sun (Microsoft Research Asia) publicaron un 4,94 % de error top-5 en ImageNet 2012, frente al 5,1 % estimado para un etiquetador humano dedicado (Russakovsky et al.). Era un 26 % de mejora relativa sobre GoogLeNet (6,66 %), ganador de 2014. Las claves fueron PReLU (ReLU con pendiente negativa aprendible) y una inicialización derivada para redes con ReLU, la que hoy se usa como `kaiming_normal_`. Los propios autores advertían que eso no significa que la visión artificial supere a la humana en reconocimiento de objetos en general.
