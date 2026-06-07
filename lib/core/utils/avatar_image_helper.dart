import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider<Object> buildAvatarImageProvider(String avatar) {
  if (avatar.isEmpty) {
    return const NetworkImage('https://i.pravatar.cc/150?u=default');
  }

  if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
    return NetworkImage(avatar);
  }

  return FileImage(File(avatar));
}
