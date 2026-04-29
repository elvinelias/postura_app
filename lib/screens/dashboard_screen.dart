import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/posture_data.dart';
import '../services/posture_provider.dart';
import '../services/bluetooth_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PosturaColors.backgroundGrey,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: PosturaColors.backgroundGrey,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              centerTitle: false,
              title: const Text(
                'POSTURA',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.0,
                  fontSize: 24,
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bluetooth_searching, color: PosturaColors.primaryBlue),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Searching for POSTURA sensor...")),
                    );
                    PosturaBluetooth().startConnection();
                },
              ),
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_outline, color: Colors.black, size: 20),
                ),
              ),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLiveTrackingCard(),
                  const SizedBox(height: 30),
                  
                  // Checklist Section
                  const Text("Daily Tasks", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  const SizedBox(height: 10),
                  _buildHabitChecklist(),
                  
                  const SizedBox(height: 30),
                  const Text("Daily Insights", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  const SizedBox(height: 15),
                  _buildStatsGrid(),
                  
                  const SizedBox(height: 30),
                  const Text("Recommended Correction", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  const SizedBox(height: 15),
                  _buildExercisePrompt(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- NEW CHECKLIST WIDGETS ---

  Widget _buildHabitChecklist() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          _buildChecklistItem("Check Posture", true),
          _buildChecklistItem("Stretches", false),
          _buildChecklistItem("Drink Water", false),
          _buildChecklistItem("Stand Up", false),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String title, bool isDone) {
    return CheckboxListTile(
      value: isDone,
      onChanged: (val) {
        // We can add logic here later to save task state
      },
      title: Text(title, 
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDone ? Colors.black : Colors.grey,
          decoration: isDone ? TextDecoration.none : TextDecoration.none,
        )
      ),
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: PosturaColors.primaryBlue,
      checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      visualDensity: VisualDensity.compact,
    );
  }

  // --- EXISTING WIDGETS ---

  Widget _buildLiveTrackingCard() {
    return ValueListenableBuilder<PostureData>(
      valueListenable: postureProvider,
      builder: (context, data, child) {
        Color zoneColor;
        switch (data.zone) {
          case PostureZone.optimal: zoneColor = PosturaColors.successGreen; break;
          case PostureZone.slouching: zoneColor = PosturaColors.warningOrange; break;
          case PostureZone.critical: zoneColor = PosturaColors.alertRed; break;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 24, offset: const Offset(0, 12))],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: zoneColor, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text("LIVE SENSOR DATA", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 10)),
                ],
              ),
              const SizedBox(height: 30),
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 220, width: 220,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: zoneColor.withOpacity(0.05), width: 10)),
                  ),
                  SizedBox(
                    height: 190, width: 190,
                    child: CircularProgressIndicator(
                      value: data.score / 100,
                      strokeWidth: 16,
                      color: zoneColor,
                      backgroundColor: PosturaColors.backgroundGrey,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    children: [
                      Text("${data.score}", style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, letterSpacing: -3)),
                      Text(data.zone.name.toUpperCase(), style: TextStyle(color: zoneColor, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Slider(
                value: data.angle,
                min: 0, max: 90,
                activeColor: zoneColor,
                onChanged: (val) => postureProvider.updateFromSensor(val),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildSmallStatCard("Upright", "5.2h", Icons.align_vertical_top_rounded, PosturaColors.primaryBlue),
        _buildSmallStatCard("Slouched", "12m", Icons.align_vertical_bottom_rounded, PosturaColors.alertRed),
        _buildSmallStatCard("Breaks", "4", Icons.self_improvement, PosturaColors.warningOrange),
        _buildSmallStatCard("Vibrations", "8", Icons.vibration, Colors.purple),
      ],
    );
  }

  Widget _buildSmallStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExercisePrompt() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(28)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
          child: const Icon(Icons.fitness_center, color: Colors.white),
        ),
        title: const Text("DAILY CORRECTION", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
        subtitle: const Text("Shoulder Roll Prep", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
      ),
    );
  }
}