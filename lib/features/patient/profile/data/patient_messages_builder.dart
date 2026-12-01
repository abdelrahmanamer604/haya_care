import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PatientMessagesBuilder {
  PatientMessagesBuilder._();

  static String cleanPreview(String raw, S s) {
    if (raw.isEmpty) return s.doctorEmptyMessagesSub;
    if (raw.startsWith('__VITAL__|')) {
      final p = raw.split('|');
      if (p.length >= 4) return '${p[1]}: ${p[2]} (${p[3]})';
    }
    return raw;
  }

  static Future<List<PatientMessageEntry>> buildEntries(
    LocalUser currentUser,
    S s,
  ) async {
    final entries = <PatientMessageEntry>[];
    final isSuper = currentUser.isSuperAdmin ||
        currentUser.id == LocalAdminConfig.superAdminId;

    if (!isSuper) {
      final supportUser =
          await LocalAuthStore.getUserById(LocalAdminConfig.superAdminId) ??
              LocalAdminConfig.buildSeedSuperAdmin();
      entries.add(await _buildEntry(
        patientId: currentUser.id,
        doctorId: LocalAdminConfig.superAdminId,
        readerRole: 'patient',
        peerName: LocalAdminConfig.superAdminName,
        peerSpecialty: s.supportTeamSubtitle,
        peerAvatar: supportUser.avatarPath,
        peerInitials: supportUser.initials,
        s: s,
      ));
    } else {
      final pids = await LocalCareBridge.getPatientIdsForDoctorChat(
        LocalAdminConfig.superAdminId,
      );
      for (final pid in pids) {
        final pUser = await LocalAuthStore.getUserById(pid);
        final pName = pUser?.fullName.isNotEmpty == true ? pUser!.fullName : pid;
        entries.add(await _buildEntry(
          patientId: pid,
          doctorId: LocalAdminConfig.superAdminId,
          readerRole: 'doctor',
          peerIdOverride: pid,
          peerName: pName,
          peerSpecialty: pUser?.email ?? '',
          peerAvatar: pUser?.avatarPath ?? '',
          peerInitials: pUser?.initials ?? 'P',
          s: s,
        ));
      }
    }

    final allReqs = await LocalCareBridge.getAllRequests();
    final accepted = allReqs.where(
      (r) =>
          r.patientId == currentUser.id &&
          r.status == 'accepted' &&
          r.doctorId != LocalAdminConfig.superAdminId,
    );
    for (final req in accepted) {
      final docUser = await LocalAuthStore.getUserById(req.doctorId);
      final spec = req.doctorSpecialty.isNotEmpty
          ? req.doctorSpecialty
          : s.familyMedicine;
      entries.add(await _buildEntry(
        patientId: currentUser.id,
        doctorId: req.doctorId,
        readerRole: 'patient',
        peerName: req.doctorName,
        peerSpecialty: spec,
        peerAvatar: docUser?.avatarPath ?? '',
        peerInitials: docUser?.initials ?? 'DR',
        s: s,
      ));
    }
    return entries;
  }

  static Future<PatientMessageEntry> _buildEntry({
    required String patientId,
    required String doctorId,
    required String readerRole,
    String? peerIdOverride,
    required String peerName,
    required String peerSpecialty,
    required String peerAvatar,
    required String peerInitials,
    required S s,
  }) async {
    final msgs = await LocalCareBridge.getMessages(patientId, doctorId);
    final unread = await LocalChatReadStore.getUnreadForThread(
      patientId: patientId,
      doctorId: doctorId,
      readerRole: readerRole,
    );
    final last = msgs.isNotEmpty ? msgs.last : null;
    final dt = last != null ? DateTime.tryParse(last.timestampIso) : null;
    final timeLabel =
        dt != null ? DateFormat('h:mm a', s.localeName).format(dt) : s.justNow;
    final peerId = peerIdOverride ?? doctorId;
    return PatientMessageEntry(
      thread: MessageThreadModel(
        id: peerId,
        name: peerName,
        lastMessage: cleanPreview(last?.text ?? '', s),
        time: timeLabel,
        unreadCount: unread,
        imagePath: peerAvatar.isNotEmpty ? peerAvatar : null,
        initials: peerInitials,
      ),
      doctor: DoctorModel(
        id: peerId,
        name: peerName,
        initials: peerInitials,
        avatarPath: peerAvatar,
        specialty: peerSpecialty,
        specialtyTitle: peerSpecialty,
        filter: DoctorSpecialtyFilter.all,
        yearsExperience: 5,
        rating: 4.9,
        patientsCount: '0',
        availabilityStatus: s.docSamerAvailability,
        bio: '—',
        slots: const [],
      ),
    );
  }
}
