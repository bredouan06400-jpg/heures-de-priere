package com.heuresdepriere.heures_de_priere

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "heures_de_priere/heading")
            .setStreamHandler(HeadingStreamHandler(applicationContext))
    }
}

/**
 * Cap magnétique de l'appareil pour la boussole de la Qibla.
 *
 * - Cap : capteur « vecteur de rotation » (fusion magnétomètre + accéléromètre
 *   + gyroscope), plus stable qu'un magnétomètre seul.
 * - Précision : statut du magnétomètre (SENSOR_STATUS_*), 0 à 3.
 * - Champ (µT) : intensité du champ magnétique calibré, pour détecter les
 *   perturbations (objets métalliques).
 *
 * La correction de déclinaison (nord magnétique → nord vrai) est faite côté
 * Dart avec le modèle WMM.
 */
class HeadingStreamHandler(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensorManager =
        context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var sink: EventChannel.EventSink? = null
    private val rotationMatrix = FloatArray(9)
    private val orientation = FloatArray(3)
    private var magneticAccuracy = -1
    private var fieldMicroTesla: Double? = null
    private var lastEmitMs = 0L

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val rotation = sensorManager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: sensorManager.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
        val magnetic = sensorManager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (rotation == null || magnetic == null) {
            events.error("NO_SENSOR", "Aucun capteur de boussole", null)
            return
        }
        sink = events
        sensorManager.registerListener(this, rotation, SensorManager.SENSOR_DELAY_UI)
        sensorManager.registerListener(this, magnetic, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) {
        sensorManager.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        when (event.sensor.type) {
            Sensor.TYPE_MAGNETIC_FIELD -> {
                val x = event.values[0]
                val y = event.values[1]
                val z = event.values[2]
                fieldMicroTesla = sqrt((x * x + y * y + z * z).toDouble())
                magneticAccuracy = event.accuracy
            }
            Sensor.TYPE_ROTATION_VECTOR, Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR -> {
                // Environ 25 mesures par seconde suffisent à une aiguille fluide.
                val now = System.currentTimeMillis()
                if (now - lastEmitMs < 40) return
                lastEmitMs = now
                SensorManager.getRotationMatrixFromVector(rotationMatrix, event.values)
                SensorManager.getOrientation(rotationMatrix, orientation)
                var degrees = Math.toDegrees(orientation[0].toDouble())
                if (degrees < 0) degrees += 360.0
                sink?.success(
                    mapOf(
                        "platform" to "android",
                        "heading" to degrees,
                        "accuracy" to magneticAccuracy,
                        "field" to fieldMicroTesla,
                    ),
                )
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) magneticAccuracy = accuracy
    }
}
