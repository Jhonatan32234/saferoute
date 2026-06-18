package com.jmj.saferoute

import android.provider.Settings
import android.view.WindowManager
import android.os.Bundle
import android.content.Context
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val GPS_CHANNEL = "com.example.seguridad/gps"
    private val USB_DEBUG_CHANNEL = "com.example.seguridad/usb_debug"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Bloqueo de capturas de pantalla
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Canal para detección de Fake GPS
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, GPS_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "checkFakeGPS") {
                checkMockLocationLive { isMock, infoCulpable ->
                    if (isMock) {
                        result.success(infoCulpable)
                    } else {
                        result.success("CLEAN")
                    }
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, USB_DEBUG_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "checkUSBDebugging") {
                val isUSBDebuggingEnabled = isUSBDebuggingEnabled()
                result.success(isUSBDebuggingEnabled)
            } else {
                result.notImplemented()
            }
        }
    }


    private fun isUSBDebuggingEnabled(): Boolean {
        return try {
            val adbEnabled = Settings.Global.getInt(
                contentResolver,
                Settings.Global.ADB_ENABLED,
                0
            )

            adbEnabled == 1
        } catch (e: Exception) {
            // Si hay error al leer la configuración, asumimos inseguro
            true
        }
    }

    // Método existente para detección de Fake GPS
    private fun checkMockLocationLive(callback: (Boolean, String) -> Unit) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager

        try {
            val providers = locationManager.getProviders(true)
            if (providers.isEmpty()) {
                callback(false, "CLEAN")
                return
            }

            val handler = android.os.Handler(android.os.Looper.getMainLooper())
            var hasResponded = false

            val locationListener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    val isMock = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) {
                        location.isMock
                    } else {
                        location.extras?.getBoolean("mockLocation", false) == true
                    }

                    if (isMock) {
                        if (!hasResponded) {
                            hasResponded = true
                            handler.removeCallbacksAndMessages(null)
                            locationManager.removeUpdates(this)
                            val infoCulpable = "Proveedor: ${location.provider} (SIMULADO) | Precision: ${location.accuracy}m"
                            callback(true, infoCulpable)
                        }
                        return
                    }

                    if (!hasResponded && (location.provider == LocationManager.GPS_PROVIDER || !locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER))) {
                        hasResponded = true
                        handler.removeCallbacksAndMessages(null)
                        locationManager.removeUpdates(this)
                        callback(false, "CLEAN")
                    }
                }

                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}
            }

            handler.postDelayed({
                if (!hasResponded) {
                    hasResponded = true
                    locationManager.removeUpdates(locationListener)
                    val lastGpsLoc = locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
                    if (lastGpsLoc != null) {
                        val isMock = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) lastGpsLoc.isMock else lastGpsLoc.extras?.getBoolean("mockLocation", false) == true
                        if (isMock) {
                            callback(true, "Respaldo Cache GPS -> Detectado Simulador Pasivo")
                            return@postDelayed
                        }
                    }
                    callback(false, "CLEAN")
                }
            }, 3500)

            if (locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                locationManager.requestSingleUpdate(LocationManager.NETWORK_PROVIDER, locationListener, android.os.Looper.getMainLooper())
            }
            if (locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                locationManager.requestSingleUpdate(LocationManager.GPS_PROVIDER, locationListener, android.os.Looper.getMainLooper())
            }

        } catch (e: SecurityException) {
            callback(true, "Error de Permisos: Falta habilitar ubicación en el dispositivo.")
        } catch (e: Exception) {
            callback(false, "CLEAN")
        }
    }
}
