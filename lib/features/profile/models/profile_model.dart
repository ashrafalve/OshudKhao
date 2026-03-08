import 'package:hive/hive.dart';

part 'profile_model.g.dart';

@HiveType(typeId: 4)
class ProfileModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late int age;

  @HiveField(3)
  late String relation; // self/spouse/parent/child/sibling/other

  @HiveField(4)
  late String bloodGroup;

  @HiveField(5)
  late String emergencyContact;

  @HiveField(6)
  String? emergencyContactName;

  @HiveField(7)
  String? photoPath;

  @HiveField(8)
  late bool isActive;

  ProfileModel({
    required this.id,
    required this.name,
    required this.age,
    required this.relation,
    required this.bloodGroup,
    required this.emergencyContact,
    this.emergencyContactName,
    this.photoPath,
    this.isActive = false,
  });
}
