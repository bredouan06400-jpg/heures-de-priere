package com.heuresdepriere.heures_de_priere

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/**
 * Widget « Prochaine prière ».
 *
 * L'application (ou sa tâche de fond) enregistre une semaine d'horaires déjà
 * calculés et formatés (voir widget_snapshot.dart). Ce code ne fait que
 * choisir la prochaine prière selon l'heure courante : aucun calcul
 * astronomique ni accès réseau ici. L'application programme une mise à jour
 * du widget à chaque heure de prière (HomeWidget.scheduleWidgetUpdates).
 */
class PrayerWidgetProvider : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val views = render(context, widgetData.getString(DATA_KEY, null))
    for (id in appWidgetIds) appWidgetManager.updateAppWidget(id, views)
  }

  private fun render(context: Context, json: String?): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.prayer_widget)
    views.setOnClickPendingIntent(
        R.id.widget_root,
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
    )
    val data = json?.let { runCatching { JSONObject(it) }.getOrNull() }
    val next = data?.let { findNext(it, System.currentTimeMillis()) }
    if (data == null || next == null) return showStale(views, data)

    // Sens de lecture de la langue de l'application (arabe : de droite à gauche).
    views.setInt(
        R.id.widget_root,
        "setLayoutDirection",
        if (data.optBoolean("rtl")) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
    )
    val prayers = data.getJSONArray("prayers")
    val day = data.getJSONArray("days").getJSONObject(next.day)
    val texts = day.getJSONArray("text")

    views.setTextViewText(R.id.next_label, data.optString("nextLabel"))
    views.setTextViewText(R.id.place, data.optString("place"))
    views.setTextViewText(R.id.next_name, prayers.optString(next.prayer))
    views.setTextViewText(R.id.next_time, texts.optString(next.prayer))
    views.setViewVisibility(R.id.stale, View.GONE)
    views.setViewVisibility(R.id.prayer_row, View.VISIBLE)

    // Compte à rebours géré par le système (aucune mise à jour à la seconde).
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
      val remaining = next.time - System.currentTimeMillis()
      views.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + remaining, null, true)
      views.setChronometerCountDown(R.id.countdown, true)
      views.setViewVisibility(R.id.countdown, View.VISIBLE)
    } else {
      views.setViewVisibility(R.id.countdown, View.GONE)
    }

    for (i in 0 until CELL_NAMES.size) {
      views.setTextViewText(CELL_NAMES[i], prayers.optString(i))
      views.setTextViewText(CELL_TIMES[i], texts.optString(i))
      val color = if (i == next.prayer) GOLD else WHITE
      views.setTextColor(CELL_TIMES[i], color)
      views.setTextColor(CELL_NAMES[i], if (i == next.prayer) GOLD else WHITE_SOFT)
    }
    return views
  }

  /** Données absentes ou trop anciennes : inviter à ouvrir l'application. */
  private fun showStale(views: RemoteViews, data: JSONObject?): RemoteViews {
    data?.optString("staleLabel")?.takeIf { it.isNotEmpty() }?.let {
      views.setTextViewText(R.id.stale, it)
    }
    data?.optString("place")?.let { views.setTextViewText(R.id.place, it) }
    views.setTextViewText(R.id.next_name, "")
    views.setTextViewText(R.id.next_time, "")
    views.setViewVisibility(R.id.countdown, View.GONE)
    views.setViewVisibility(R.id.prayer_row, View.GONE)
    views.setViewVisibility(R.id.stale, View.VISIBLE)
    return views
  }

  private data class Next(val day: Int, val prayer: Int, val time: Long)

  /** Première prière dont l'heure n'est pas encore passée. */
  private fun findNext(data: JSONObject, now: Long): Next? {
    val days = data.optJSONArray("days") ?: return null
    for (d in 0 until days.length()) {
      val times = days.getJSONObject(d).getJSONArray("times")
      for (p in 0 until times.length()) {
        val t = times.getLong(p)
        if (t > now) return Next(d, p, t)
      }
    }
    return null
  }

  private companion object {
    /** Clé partagée avec home_widget_gateway.dart. */
    const val DATA_KEY = "prayer_widget"
    const val GOLD = 0xFFE3C766.toInt()
    const val WHITE = 0xFFFFFFFF.toInt()
    const val WHITE_SOFT = 0xCCFFFFFF.toInt()
    val CELL_NAMES = intArrayOf(R.id.p0_name, R.id.p1_name, R.id.p2_name, R.id.p3_name, R.id.p4_name)
    val CELL_TIMES = intArrayOf(R.id.p0_time, R.id.p1_time, R.id.p2_time, R.id.p3_time, R.id.p4_time)
  }
}
