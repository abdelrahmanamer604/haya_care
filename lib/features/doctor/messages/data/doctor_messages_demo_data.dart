import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/l10n/app_localizations.dart';

List<DoctorMessageThreadModel> getDoctorMessagesDemo(S s) => [
      DoctorMessageThreadModel(
        id: 't_1',
        initials: 'أخ',
        patientName: s.doctorDemoPatient1,
        lastMessage: s.doctorDemoMsg1,
        timeAgo: s.doctorDemoTime1024,
        unreadCount: 3,
        messages: [
          DoctorChatMessageModel(id: 'm_1', text: s.doctorDemoMsg1, dayLabel: s.doctorDemoTimeSunday, timeLabel: s.doctorDemoTime1024, isFromDoctor: false),
        ],
      ),
      DoctorMessageThreadModel(
        id: 't_2',
        initials: 'سم',
        patientName: s.doctorDemoReq1,
        lastMessage: s.doctorDemoMsg2,
        timeAgo: s.doctorDemoAct3Time,
        unreadCount: 0,
        messages: [
          DoctorChatMessageModel(id: 'm_2', text: s.doctorQuickReply2, dayLabel: s.doctorDemoAct3Time, timeLabel: s.doctorDemoTime1024, isFromDoctor: true),
          DoctorChatMessageModel(id: 'm_3', text: s.doctorDemoMsg2, dayLabel: s.doctorDemoAct3Time, timeLabel: s.doctorDemoTime1024, isFromDoctor: false),
        ],
      ),
      DoctorMessageThreadModel(
        id: 't_3',
        initials: 'عع',
        patientName: s.doctorDemoPatient5,
        lastMessage: s.doctorDemoMsg3,
        timeAgo: s.doctorDemoTimeSunday,
        unreadCount: 1,
        messages: [
          DoctorChatMessageModel(id: 'm_4', text: s.doctorDemoMsg3, dayLabel: s.doctorDemoTimeSunday, timeLabel: s.doctorDemoTime1024, isFromDoctor: false),
        ],
      ),
    ];
