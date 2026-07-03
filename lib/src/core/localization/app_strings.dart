import 'package:flutter/material.dart';

import '../models/app_models.dart';

extension AppStringsBuildContextX on BuildContext {
  AppStrings get strings => AppStrings.of(this);
}

class AppStrings {
  AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) {
    return AppStrings(Localizations.localeOf(context));
  }

  bool get isRussian => locale.languageCode.toLowerCase().startsWith('ru');

  String get appTitle => 'Beauty Studio';
  String get logout => isRussian ? 'Выйти' : 'Log out';
  String get emailLabel => 'Email';
  String get passwordLabel => isRussian ? 'Пароль' : 'Password';
  String get loginTitle => isRussian ? 'С возвращением' : 'Welcome back';
  String get loginSubtitle => isRussian
      ? 'Войдите в аккаунт, чтобы управлять услугами, мастерами и своими записями.'
      : 'Sign in to manage services, masters, and your appointments.';
  String get enterPasswordHint =>
      isRussian ? 'Введите пароль' : 'Enter your password';
  String get loggingIn => isRussian ? 'Входим...' : 'Signing in...';
  String get login => isRussian ? 'Войти' : 'Sign in';
  String get createAccount => isRussian ? 'Создать аккаунт' : 'Create account';
  String get registerTitle =>
      isRussian ? 'Создайте профиль' : 'Create your profile';
  String get registerSubtitle => isRussian
      ? 'Заполните несколько полей и получите доступ к удобному личному кабинету.'
      : 'Fill in a few details to access your personal account.';
  String get fullNameLabel => isRussian ? 'ФИО' : 'Full name';
  String get fullNameHint =>
      isRussian ? 'Например, Анна Петрова' : 'For example, Anna Peterson';
  String get phoneLabel => isRussian ? 'Телефон' : 'Phone';
  String get newPasswordHint =>
      isRussian ? 'Придумайте пароль' : 'Create a password';
  String get registering => isRussian ? 'Создаем...' : 'Creating...';
  String get register => isRussian ? 'Зарегистрироваться' : 'Register';
  String get alreadyHaveAccount =>
      isRussian ? 'Уже есть аккаунт' : 'Already have an account';
  String get chooseFilter => isRussian ? 'Выберите фильтр' : 'Choose a filter';
  String get glasses => isRussian ? 'Очки' : 'Glasses';
  String get glassesTryOn => isRussian ? 'Примерка очков' : 'Virtual glasses';
  String get cameraPreviewUnavailable => isRussian
      ? 'Размер превью камеры недоступен.'
      : 'Camera preview size is unavailable.';
  String get pointCameraToFace => isRussian
      ? 'Наведите фронтальную камеру на лицо.'
      : 'Point the front camera at your face.';
  String get showingModel =>
      isRussian ? 'Отображается 3D-модель assets/models/glasses.glb.' : 'Showing the 3D model assets/models/glasses.glb.';
  String get clientOffice => isRussian ? 'Кабинет клиента' : 'Client dashboard';
  String get cameraFilters =>
      isRussian ? 'Фильтры камеры' : 'Camera filters';
  String get servicesTab => isRussian ? 'Услуги' : 'Services';
  String get bookingTab => isRussian ? 'Запись' : 'Booking';
  String get myAppointmentsTab =>
      isRussian ? 'Мои записи' : 'My appointments';
  String get serviceCategoriesTitle =>
      isRussian ? 'Категории услуг' : 'Service categories';
  String get serviceCategoriesSubtitle => isRussian
      ? 'Нажмите на интересующую категорию, чтобы сразу перейти к записи.'
      : 'Tap a category to jump straight to booking.';
  String get noDescription => isRussian ? 'Без описания' : 'No description';
  String get goToMasterSelection => isRussian
      ? 'Перейти к выбору мастера'
      : 'Go to master selection';
  String get chooseMasterTitle =>
      isRussian ? 'Выберите мастера' : 'Choose a master';
  String get chooseMasterSubtitle => isRussian
      ? 'Те, кто работает в выбранной категории.'
      : 'Those who work in the selected category.';
  String get chooseMasterServiceTitle =>
      isRussian ? 'Выберите услугу мастера' : 'Choose a master service';
  String get chooseMasterServiceSubtitle => isRussian
      ? 'Слоты считаются автоматически по длительности услуги.'
      : 'Slots are calculated automatically from the service duration.';
  String get minutesShort => isRussian ? 'мин' : 'min';
  String get masterPortfolioTitle =>
      isRussian ? 'Портфолио мастера' : 'Master portfolio';
  String get masterPortfolioSubtitle => isRussian
      ? 'Откройте фото на весь экран и пролистывайте их.'
      : 'Open photos full screen and swipe through them.';
  String get masterHasNoPhotos =>
      isRussian ? 'У этого мастера пока нет фото.' : 'This master has no photos yet.';
  String get chooseDateAndSlotTitle =>
      isRussian ? 'Выберите дату и слот' : 'Choose a date and slot';
  String get chooseServiceFirstSubtitle => isRussian
      ? 'Сначала выберите услугу, затем откроются корректные слоты.'
      : 'Choose a service first, then the available slots will appear.';
  String serviceDurationSubtitle(int minutes) => isRussian
      ? 'Длительность услуги: $minutes мин.'
      : 'Service duration: $minutes min.';
  String get visitDateLabel => isRussian ? 'Дата визита' : 'Visit date';
  String get showAvailableSlots =>
      isRussian ? 'Показать свободные слоты' : 'Show available slots';
  String get slotsAppearHere => isRussian
      ? 'Свободные слоты появятся здесь после выбора даты.'
      : 'Available slots will appear here after you choose a date.';
  String get creatingAppointment =>
      isRussian ? 'Создаем запись...' : 'Creating appointment...';
  String get createAppointment =>
      isRussian ? 'Создать запись' : 'Create appointment';
  String get yourAppointments =>
      isRussian ? 'Ваши записи' : 'Your appointments';
  String get yourAppointmentsSubtitle => isRussian
      ? 'Следите за временем визита и обновляйте список свайпом вниз.'
      : 'Track your visit time and refresh the list with pull to refresh.';
  String get refresh => isRussian ? 'Обновить' : 'Refresh';
  String get noAppointmentsYet =>
      isRussian ? 'Пока нет записей.' : 'No appointments yet.';
  String get startByChoosingService => isRussian
      ? 'Начните с выбора услуги, мастера и свободного слота.'
      : 'Start by choosing a service, master, and available slot.';
  String get startsAt => isRussian ? 'Начало' : 'Start';
  String get endsAt => isRussian ? 'Конец' : 'End';
  String get cancelAppointment =>
      isRussian ? 'Отменить запись' : 'Cancel appointment';
  String get masterOffice => isRussian ? 'Кабинет мастера' : 'Master dashboard';
  String get appointmentsTab => isRussian ? 'Записи' : 'Appointments';
  String get scheduleTab => isRussian ? 'График' : 'Schedule';
  String get portfolioTab => isRussian ? 'Портфолио' : 'Portfolio';
  String get refreshAppointments =>
      isRussian ? 'Обновить записи' : 'Refresh appointments';
  String clientLabel(String name) =>
      isRussian ? 'Клиент: $name' : 'Client: $name';
  String get serviceIdLabel => isRussian ? 'Услуга ID' : 'Service ID';
  String get statusLabel => isRussian ? 'Статус' : 'Status';
  String get categoryLabel => isRussian ? 'Категория' : 'Category';
  String get serviceNameLabel =>
      isRussian ? 'Название услуги' : 'Service name';
  String get descriptionLabel => isRussian ? 'Описание' : 'Description';
  String get priceLabel => isRussian ? 'Цена' : 'Price';
  String get durationMinutesLabel =>
      isRussian ? 'Длительность, мин' : 'Duration, min';
  String get addService => isRussian ? 'Добавить услугу' : 'Add service';
  String priceValue(Object value) =>
      isRussian ? 'Цена: $value' : 'Price: $value';
  String durationValue(Object value) =>
      isRussian ? 'Длительность: $value мин' : 'Duration: $value min';
  String get delete => isRussian ? 'Удалить' : 'Delete';
  String get uploading => isRussian ? 'Загрузка...' : 'Uploading...';
  String get addPhoto => isRussian ? 'Добавить фото' : 'Add photo';
  String get emptyPortfolio =>
      isRussian ? 'Портфолио пока пустое' : 'Portfolio is empty for now';
  String get workIntervals =>
      isRussian ? 'Рабочие интервалы' : 'Working intervals';
  String get workIntervalsSubtitle => isRussian
      ? 'Добавляйте интервалы и проверяйте, как они попали в расписание.'
      : 'Add intervals and verify that they appear in the schedule.';
  String get refreshSchedule =>
      isRussian ? 'Обновить график' : 'Refresh schedule';
  String get dateLabel => isRussian ? 'Дата' : 'Date';
  String get startTimeLabel =>
      isRussian ? 'Начало HH:mm:ss' : 'Start HH:mm:ss';
  String get startTimeHint =>
      isRussian ? 'Например, 10:00:00' : 'For example, 10:00:00';
  String get endTimeLabel => isRussian ? 'Конец HH:mm:ss' : 'End HH:mm:ss';
  String get endTimeHint =>
      isRussian ? 'Например, 18:00:00' : 'For example, 18:00:00';
  String get addInterval =>
      isRussian ? 'Добавить интервал' : 'Add interval';
  String scheduleListTitle(int count) => isRussian
      ? 'Список расписания ($count)'
      : 'Schedule list ($count)';
  String get noScheduleIntervals => isRussian
      ? 'Интервалы расписания пока не найдены.'
      : 'No schedule intervals found yet.';
  String get userManagement =>
      isRussian ? 'Управление пользователями' : 'User management';
  String get newServiceCategory =>
      isRussian ? 'Новая категория услуг' : 'New service category';
  String get nameLabel => isRussian ? 'Название' : 'Name';
  String get creating => isRussian ? 'Создание...' : 'Creating...';
  String get createCategory =>
      isRussian ? 'Создать категорию' : 'Create category';
  String get emailValueLabel => isRussian ? 'Email' : 'Email';
  String get phoneValueLabel => isRussian ? 'Телефон' : 'Phone';
  String get roleValueLabel => isRussian ? 'Роль' : 'Role';
  String get noPhone => '—';
  String get saving => isRussian ? 'Сохранение...' : 'Saving...';
  String get makeMaster =>
      isRussian ? 'Сделать мастером' : 'Make master';
  String get makeClient =>
      isRussian ? 'Сделать клиентом' : 'Make client';
  String get mastersSchedule =>
      isRussian ? 'Расписание мастеров' : 'Masters schedule';
  String get noMastersFound =>
      isRussian ? 'Мастера пока не найдены.' : 'No masters found yet.';
  String get show => isRussian ? 'Показать' : 'Show';
  String masterIntervalsTitle(int id) => isRussian
      ? 'Интервалы мастера #$id'
      : 'Master #$id intervals';
  String get noSelectedMasterIntervals => isRussian
      ? 'Для выбранного мастера интервалы не найдены.'
      : 'No intervals found for the selected master.';
  String get userFallback => isRussian ? 'Пользователь' : 'User';

  String roleLabel(UserRole role) {
    return switch (role) {
      UserRole.client => isRussian ? 'Клиент' : 'Client',
      UserRole.master => isRussian ? 'Мастер' : 'Master',
      UserRole.admin => isRussian ? 'Администратор' : 'Admin',
    };
  }

  String appointmentStatusLabel(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.created => isRussian ? 'Создана' : 'Created',
      AppointmentStatus.confirmed => isRussian ? 'Подтверждена' : 'Confirmed',
      AppointmentStatus.cancelled => isRussian ? 'Отменена' : 'Cancelled',
      AppointmentStatus.completed => isRussian ? 'Завершена' : 'Completed',
    };
  }

  String masterWithId(int id) => isRussian ? 'Мастер #$id' : 'Master #$id';
  String clientWithId(int id) => isRussian ? 'Клиент #$id' : 'Client #$id';
  String serviceWithId(int id) => isRussian ? 'Услуга #$id' : 'Service #$id';

  String localizeMessage(String raw) {
    final message = raw.trim();
    if (message.isEmpty) return raw;

    const exact = <String, Map<String, String>>{
      'Ошибка сети': {'ru': 'Ошибка сети', 'en': 'Network error'},
      'Сервер временно недоступен. Повторите попытку позже.': {
        'ru': 'Сервер временно недоступен. Повторите попытку позже.',
        'en': 'The server is temporarily unavailable. Please try again later.',
      },
      'Сервис временно недоступен. Повторите попытку позже.': {
        'ru': 'Сервис временно недоступен. Повторите попытку позже.',
        'en': 'The service is temporarily unavailable. Please try again later.',
      },
      'Сервер не ответил вовремя. Повторите попытку позже.': {
        'ru': 'Сервер не ответил вовремя. Повторите попытку позже.',
        'en': 'The server did not respond in time. Please try again later.',
      },
      'Пользователи не найдены': {
        'ru': 'Пользователи не найдены',
        'en': 'No users found',
      },
      'Введите название и описание категории': {
        'ru': 'Введите название и описание категории',
        'en': 'Enter a category name and description',
      },
      'Категория создана': {
        'ru': 'Категория создана',
        'en': 'Category created',
      },
      'Расписание мастера пустое': {
        'ru': 'Расписание мастера пустое',
        'en': 'The master schedule is empty',
      },
      'Заполните email и пароль': {
        'ru': 'Заполните email и пароль',
        'en': 'Enter your email and password',
      },
      'Заполните все поля': {
        'ru': 'Заполните все поля',
        'en': 'Fill in all fields',
      },
      'Выберите мастера, услугу и дату': {
        'ru': 'Выберите мастера, услугу и дату',
        'en': 'Choose a master, service, and date',
      },
      'Выберите услугу, мастера и слот': {
        'ru': 'Выберите услугу, мастера и слот',
        'en': 'Choose a service, master, and slot',
      },
      'Запись успешно создана': {
        'ru': 'Запись успешно создана',
        'en': 'Appointment created successfully',
      },
      'Запись отменена': {
        'ru': 'Запись отменена',
        'en': 'Appointment cancelled',
      },
      'Статус обновлен': {
        'ru': 'Статус обновлен',
        'en': 'Status updated',
      },
      'Проверьте поля услуги': {
        'ru': 'Проверьте поля услуги',
        'en': 'Check the service fields',
      },
      'Услуга добавлена': {
        'ru': 'Услуга добавлена',
        'en': 'Service added',
      },
      'Услуга удалена': {
        'ru': 'Услуга удалена',
        'en': 'Service deleted',
      },
      'Проверьте поля расписания': {
        'ru': 'Проверьте поля расписания',
        'en': 'Check the schedule fields',
      },
      'Интервал добавлен': {
        'ru': 'Интервал добавлен',
        'en': 'Interval added',
      },
      'Интервал удален': {
        'ru': 'Интервал удален',
        'en': 'Interval deleted',
      },
      'Фото добавлено': {
        'ru': 'Фото добавлено',
        'en': 'Photo added',
      },
      'Фото удалено': {
        'ru': 'Фото удалено',
        'en': 'Photo deleted',
      },
      'Камера на устройстве не найдена.': {
        'ru': 'Камера на устройстве не найдена.',
        'en': 'No camera was found on this device.',
      },
    };

    final exactMatch = exact[message];
    if (exactMatch != null) {
      return exactMatch[isRussian ? 'ru' : 'en']!;
    }

    if (message.startsWith('Мастер #')) {
      return isRussian
          ? message
          : message.replaceFirst('Мастер #', 'Master #');
    }
    if (message.startsWith('Клиент #')) {
      return isRussian
          ? message
          : message.replaceFirst('Клиент #', 'Client #');
    }
    if (message.startsWith('Услуга #')) {
      return isRussian
          ? message
          : message.replaceFirst('Услуга #', 'Service #');
    }
    if (message == 'Пользователь') {
      return userFallback;
    }

    final serverErrorMatch = RegExp(
      r'^Ошибка сервера(?: \((\d+)\))?\. Повторите попытку позже\.$',
    ).firstMatch(message);
    if (serverErrorMatch != null) {
      if (isRussian) return message;
      final code = serverErrorMatch.group(1);
      return code == null
          ? 'Server error. Please try again later.'
          : 'Server error ($code). Please try again later.';
    }

    return raw;
  }
}
