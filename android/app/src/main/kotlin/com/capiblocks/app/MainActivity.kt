package com.capiblocks.app

import android.os.Build
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Estatísticas da abertura (lib/services/idade_processo.dart): há
        // quantos milissegundos o Android criou o processo do app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "capiblocks/abertura")
            .setMethodCallHandler { call, result ->
                if (call.method == "idadeDoProcesso" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    result.success(SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime())
                } else {
                    result.notImplemented()
                }
            }
    }
}
