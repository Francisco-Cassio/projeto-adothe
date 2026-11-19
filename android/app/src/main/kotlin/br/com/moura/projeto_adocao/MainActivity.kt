package br.com.moura.projeto_adocao

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.net.Uri
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.auth.api.signin.GoogleSignIn
import com.google.android.gms.auth.api.signin.GoogleSignInClient
import com.google.android.gms.auth.api.signin.GoogleSignInOptions
import com.google.android.gms.common.api.ApiException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val urlChannelName = "br.com.moura.projeto_adocao/url_opener"
    private val googleChannelName = "br.com.moura.projeto_adocao/google_auth"
    private val rcGoogleSignIn = 9001
    private val rcLocationPerm = 9002

    private var pendingGoogleResult: MethodChannel.Result? = null
    private var pendingLocationResult: MethodChannel.Result? = null
    private var googleClient: GoogleSignInClient? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, urlChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "getCurrentLocation" -> {
                        handleGetLocation(result)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, googleChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "signIn" -> {
                        val webClientId = call.argument<String>("webClientId")?.trim().orEmpty()
                        if (webClientId.isEmpty()) {
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "code" to "missing-web-client-id",
                                    "message" to "GOOGLE_WEB_CLIENT_ID não configurado no build do APK."
                                )
                            )
                            return@setMethodCallHandler
                        }
                        if (pendingGoogleResult != null) {
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "code" to "in-progress",
                                    "message" to "Login com Google já está em andamento."
                                )
                            )
                            return@setMethodCallHandler
                        }
                        try {
                            val gso = GoogleSignInOptions.Builder(GoogleSignInOptions.DEFAULT_SIGN_IN)
                                .requestIdToken(webClientId)
                                .requestEmail()
                                .build()
                            val client = GoogleSignIn.getClient(this, gso)
                            googleClient = client
                            pendingGoogleResult = result
                            client.signOut().addOnCompleteListener {
                                @Suppress("DEPRECATION")
                                startActivityForResult(client.signInIntent, rcGoogleSignIn)
                            }
                        } catch (e: Exception) {
                            pendingGoogleResult = null
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "code" to "google-init-error",
                                    "message" to (e.message ?: "Erro ao iniciar Login com Google.")
                                )
                            )
                        }
                    }
                    "signOut" -> {
                        try {
                            googleClient?.signOut()
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleGetLocation(result: MethodChannel.Result) {
        val fineGranted = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED

        if (fineGranted || coarseGranted) {
            result.success(readBestLastLocation())
            return
        }

        if (pendingLocationResult != null) {
            result.success(null)
            return
        }
        pendingLocationResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ),
            rcLocationPerm
        )
    }

    private fun readBestLastLocation(): Map<String, Double>? {
        return try {
            val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return null
            val providers = lm.getProviders(true)
            var best: Location? = null
            for (provider in providers) {
                @Suppress("MissingPermission")
                val loc = lm.getLastKnownLocation(provider) ?: continue
                if (best == null || loc.accuracy < best.accuracy) {
                    best = loc
                }
            }
            if (best != null) {
                mapOf("lat" to best.latitude, "lng" to best.longitude)
            } else {
                null
            }
        } catch (_: Exception) {
            null
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == rcLocationPerm) {
            val res = pendingLocationResult
            pendingLocationResult = null
            val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
            res?.success(if (granted) readBestLastLocation() else null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == rcGoogleSignIn) {
            val res = pendingGoogleResult ?: return
            pendingGoogleResult = null
            try {
                val task = GoogleSignIn.getSignedInAccountFromIntent(data)
                val account = task.getResult(ApiException::class.java)
                val idToken = account?.idToken
                if (idToken.isNullOrBlank()) {
                    res.success(
                        mapOf(
                            "ok" to false,
                            "code" to "missing-id-token",
                            "message" to "Google não retornou token de autenticação."
                        )
                    )
                } else {
                    res.success(
                        mapOf(
                            "ok" to true,
                            "idToken" to idToken,
                            "email" to (account.email ?: ""),
                            "displayName" to (account.displayName ?: "")
                        )
                    )
                }
            } catch (e: ApiException) {
                val code = if (e.statusCode == 12501) "popup-closed-by-user" else "google-api-${e.statusCode}"
                val msg = when (e.statusCode) {
                    12501 -> "Login com Google cancelado."
                    10 -> "SHA-1 do app ainda não vinculado no Console do Firebase (código 10)."
                    else -> "Falha no Login com Google (código ${e.statusCode})."
                }
                res.success(mapOf("ok" to false, "code" to code, "message" to msg))
            } catch (e: Exception) {
                res.success(
                    mapOf(
                        "ok" to false,
                        "code" to "google-error",
                        "message" to (e.message ?: "Erro ao autenticar com o Google.")
                    )
                )
            }
        }
    }
}
