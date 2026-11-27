"""Crea rocas_web.tflite: una copia de rocas.tflite con tamaño de entrada FIJO.

¿Por qué? El modelo exportado acepta "cualquier cantidad de fotos a la vez"
(forma [-1, 224, 224, 3]). La app de celular (tflite_flutter) lo acepta, pero
LiteRT.js (la versión web) exige una forma fija. Esta copia dice "1 foto por vez"
([1, 224, 224, 3]). Los pesos del modelo (lo que aprendió) no cambian.

Uso (necesita tensorflow instalado, por ejemplo en Colab):
    python modelo_para_web.py ../exportado/rocas.tflite ../exportado/rocas_web.tflite
"""
import sys

import numpy as np
import tensorflow as tf
from tensorflow.lite.tools import flatbuffer_utils


def fijar_tamanio(origen, destino):
    modelo = flatbuffer_utils.read_model(origen)
    cambiados = 0
    for subgrafo in modelo.subgraphs:
        for tensor in subgrafo.tensors:
            firma = tensor.shapeSignature
            if firma is not None and any(d == -1 for d in firma):
                # La forma "real" ya es [1, 224, 224, 3]; borramos la firma con -1.
                tensor.shapeSignature = None
                cambiados += 1
    flatbuffer_utils.write_model(modelo, destino)
    return cambiados


def comprobar(origen, destino):
    """Las dos versiones tienen que dar exactamente el mismo resultado."""
    rng = np.random.default_rng(0)
    for _ in range(3):
        foto = rng.uniform(0, 255, (1, 224, 224, 3)).astype(np.float32)
        salidas = []
        for ruta in (origen, destino):
            interprete = tf.lite.Interpreter(model_path=ruta)
            interprete.allocate_tensors()
            entrada = interprete.get_input_details()[0]
            interprete.set_tensor(entrada["index"], foto)
            interprete.invoke()
            salidas.append(interprete.get_tensor(interprete.get_output_details()[0]["index"]))
        assert np.allclose(salidas[0], salidas[1], atol=1e-6), "¡Las salidas no coinciden!"
    detalle = tf.lite.Interpreter(model_path=destino).get_input_details()[0]
    print("Entrada de la versión web:", list(detalle["shape_signature"]))


if __name__ == "__main__":
    origen, destino = sys.argv[1], sys.argv[2]
    n = fijar_tamanio(origen, destino)
    comprobar(origen, destino)
    print(f"Listo: {destino} ({n} tensores con tamaño fijo). Da los mismos resultados que el original.")
