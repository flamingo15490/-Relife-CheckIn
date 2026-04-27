package com.example.visualized_life

import android.content.Context
import androidx.compose.ui.graphics.Color
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider

class VisualizedLifeWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val prefs = context.getSharedPreferences(
            "FlutterSharedPreferences", Context.MODE_PRIVATE)

        val level = prefs.getString("flutter.widget_level", "1") ?: "1"
        val totalXp = prefs.getString("flutter.widget_total_xp", "0") ?: "0"
        val todayXp = prefs.getString("flutter.widget_today_xp", "0") ?: "0"
        val streak = prefs.getString("flutter.widget_streak", "0") ?: "0"

        provideContent {
            Column(
                modifier = GlanceModifier
                    .appWidgetBackground()
                    .background(Color(0xFF1A237E))
                    .cornerRadius(16)
                    .padding(16)
                    .fillMaxWidth(),
            ) {
                Text(
                    text = "人生打卡系统",
                    style = TextStyle(
                        color = ColorProvider(Color(0xFFFFFFFF)),
                        fontWeight = FontWeight.Bold
                    )
                )
                Spacer(modifier = GlanceModifier.height(8))
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                ) {
                    Text(
                        text = "Lv.$level",
                        style = TextStyle(
                            color = ColorProvider(Color(0xFFFFD54F)),
                            fontWeight = FontWeight.Bold
                        )
                    )
                    Spacer(modifier = GlanceModifier.width(16))
                    Text(
                        text = "总XP: $totalXp",
                        style = TextStyle(
                            color = ColorProvider(Color(0xFFFFFFFF))
                        )
                    )
                }
                Spacer(modifier = GlanceModifier.height(4))
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                ) {
                    Text(
                        text = "今日: $todayXp XP",
                        style = TextStyle(
                            color = ColorProvider(Color(0xFF81C784))
                        )
                    )
                    Spacer(modifier = GlanceModifier.width(16))
                    Text(
                        text = "连续: $streak 天",
                        style = TextStyle(
                            color = ColorProvider(Color(0xFFFF8A65))
                        )
                    )
                }
            }
        }
    }
}

class VisualizedLifeWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = VisualizedLifeWidget()
}
