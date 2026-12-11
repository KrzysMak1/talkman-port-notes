# X-phone SystemUI layouts from Android 11 (moved out 26.11.2026)

These three compile-time overlays replaced whole SystemUI layouts with their Android 11 versions.
Android 12L SystemUI requires views they lack, so SystemUI crashed in a loop on the first 12L boot
(black screen; `StatusBarViewModule.getLockIconView` returned null):

| Layout | Ids 12L needs that the overlay lacks |
| --- | --- |
| `status_bar_expanded.xml` | lock_icon_view, lock_icon, lock_icon_bg, keyguard_qs_user_switch_stub, keyguard_user_switcher_stub, preview_container, qs_edge_guideline, qs_header_stub, shade_falsing_tap_again |
| `status_bar_notification_row.xml` | expandableNotificationRow |
| `navigation_bar.xml` | navigation_bar_view |

Until they are re-done on top of the 12L layouts, 12L uses the stock layouts for these three.
