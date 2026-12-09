//
//  LocalizationService.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import Foundation

public enum AppLanguage: String, CaseIterable, Identifiable {
    case russian = "Русский"
    case kazakh = "Қазақша"
    case english = "English"
    
    public var id: String { self.rawValue }
    
    public var code: String {
        switch self {
        case .russian: return "ru"
        case .kazakh: return "kk"
        case .english: return "en"
        }
    }

    public var locale: Locale {
        switch self {
        case .russian: return Locale(identifier: "ru_KZ")
        case .kazakh: return Locale(identifier: "kk_KZ")
        case .english: return Locale(identifier: "en_US")
        }
    }
}

@Observable
public final class LocalizationService {
    public var currentLanguage: AppLanguage = .kazakh {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "SelectedAppLanguage")
        }
    }

    public var currentLanguageCode: String {
        currentLanguage.code
    }
    
    public init() {
        if let savedLang = UserDefaults.standard.string(forKey: "SelectedAppLanguage"),
           let lang = AppLanguage(rawValue: savedLang) {
            self.currentLanguage = lang
        }
    }
    
    public func localized(_ key: String) -> String {
        if let value = localizedStrings[currentLanguage.code]?[key], !value.isEmpty {
            return value
        }
        if let fallback = localizedStrings["en"]?[key], !fallback.isEmpty {
            return fallback
        }
        return key
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }

    public func formatPrice(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.locale = currentLanguage.locale
        let numberString = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "\(numberString) ₸"
    }

    public func formatHourlyRate(_ amount: Int) -> String {
        let unit: String
        switch currentLanguage {
        case .russian: unit = "ч"
        case .kazakh: unit = "сағ"
        case .english: unit = "hr"
        }
        return "\(formatPrice(amount)) / \(unit)"
    }

    public func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = currentLanguage.locale
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    public func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = currentLanguage.locale
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private let localizedStrings: [String: [String: String]] = [
        "ru": [
            // Tabs
            "home": "Главная",
            "courts": "Корты",
            "radar": "Соперники",
            "profile": "Профиль",
            
            // Home Dashboard
            "home_court": "Главная",
            "hello_user": "Привет, Аллан!",
            "club_pro": "КЛУБ ПРО",
            "online_count": "ОНЛАЙН: 14",
            "active_game": "БЛИЖАЙШИЙ МАТЧ",
            "time_left": "Сегодня · 18:00 – 19:30",
            "qr_pass": "Открыть QR-билет",
            "book_court_btn": "Забронировать корт",
            "book_subtitle": "Свободные слоты",
            "find_opponent": "Найти соперника",
            "radar_subtitle": "Подбор игроков",
            "tournaments": "Турниры",
            "tournaments_sub": "Сетки и события",
            "coaches": "Тренеры",
            "coaches_sub": "Персональные тренировки",
            "registration": "РЕГИСТРАЦИЯ",
            "tournament_name": "Almaty Open Cup 2027",
            "tournament_desc": "Masters · 18–20 Апреля · Qazaq Tennis Center",
            "nearby_courts": "Корты рядом",
            "more": "Все",
            "view_details": "Подробнее",
            "book_short": "Бронь",
            "opponent_radar": "Радар соперников",
            "opponent_radar_desc": "Игроки вашего уровня (4.0 – 4.5)",
            "play": "Вызвать",
            "qr_alert_title": "QR Пропуск",
            "qr_alert_msg": "Ваш клубный пропуск действителен для Almaty Tennis Club (Корт #3). Предъявите на турникет.",
            "qr_turnstile_hint": "Предъявите код на сканере турникета.",
            "close_pass": "Закрыть пропуск",
            
            // Radar & Matchmaking
            "player_matchmaker": "ПОДБОР СОПЕРНИКА",
            "match_radar_title": "Найти соперника",
            "find_opponent_title": "Найдите соперника",
            "scanning_courts": "ПОИСК ИГРОКОВ",
            "finding_players": "Подбираем доступных соперников рядом...",
            "nearby_opponents": "Доступные игроки",
            "challenge": "Вызвать",
            "challenged": "Вызов отправлен",
            "available_today": "Доступны сегодня",
            "all_surfaces": "Все покрытия",
            "no_players_found": "Нет игроков по выбранным параметрам",
            "adjust_filters_hint": "Попробуйте сбросить фильтры покрытия или времени.",
            "reset_filters": "Сбросить фильтры",
            "refresh_players": "Обновить список игроков",
            
            // Courts & Catalog
            "court_catalog": "КАТАЛОГ КОРТОВ",
            "search_court_placeholder": "Поиск клуба, корта или района",
            "filter_all": "Все",
            "filter_clay": "Грунт",
            "filter_hard": "Хард",
            "filter_indoor": "Крытый",
            "select_time_slot": "Выберите слот",
            "available_slots": "Доступные слоты",
            "select_multiple": "Можно выбрать несколько слотов",
            "confirm_booking": "Подтвердить бронь",
            "court_rental": "Аренда корта",
            "amenity_shower": "Душ &\nСауна",
            "amenity_parking": "Паркинг",
            "amenity_gear": "Прокат\nинвентаря",
            "amenity_led": "LED\nПрожек",
            "gear_rental_title": "Мячи & Прокат ракеток",
            "gear_rental_desc": "2 ракетки Wilson + 3 мяча Babolat",
            "details_title": "Детализация",
            "court_rental_line": "Аренда корта",
            "gear_rental_line": "Инвентарь (2 ракетки + набор мячей)",
            "service_fee": "Сервисный сбор GET COURT",
            "free": "Бесплатно",
            "total_label": "Итого:",
            "book_cta": "Забронировать",
            "no_favorites": "Нет избранных кортов",
            "add_favorites_hint": "Добавляйте корты в избранное в каталоге.",
            "favorite_courts_title": "Избранные корты",

            // Venue Assistant & FAQ
            "rules_and_venue_faq": "Правила и FAQ площадки",
            "faq_cancellation": "Условия отмены?",
            "faq_indoor_shoes": "Обувь для зала?",
            "faq_split_pay_deadline": "Дедлайн сплит-оплаты?",
            "checking_venue_rules": "Проверяем правила площадки...",
            "ask_venue_placeholder": "Спросите о правилах, парковке, дожде...",
            "send_question": "Отправить вопрос",
            "retry": "Повторить",
            
            // Payment & Host / Split
            "payment_mode": "Режим оплаты",
            "host_pays_all": "Оплатить полностью",
            "split_payment": "Разделить оплату с игроками",
            "host_summary": "Вы оплачиваете полную стоимость бронирования.",
            "split_summary": "Заявка на сплит создаётся после бронирования. Ваша доля к оплате:",
            "participants_count": "Количество участников",
            "your_share": "ВАША ДОЛЯ К ОПЛАТЕ",
            "split_created": "ЗАЯВКА НА СПЛИТ СОЗДАНА",
            "split_success_desc": "Ссылка на оплату подготовлена для участников. Ожидается оплата долей.",
            "role_label": "Роль",
            "host_full_role": "Хост (Полная оплата)",
            "host_split_role": "Хост (Сплит — ожидает доплаты)",
            "create_and_share": "Создать и поделиться",
            
            // Profile
            "profile_title": "Профиль",
            "player_profile": "ПРОФИЛЬ ИГРОКА",
            "sparring_active": "Открыт к спаррингу",
            "seeking_partner": "Уровень NTRP 4.5+",
            "rating": "РЕЙТИНГ",
            "matches": "МАТЧИ",
            "wins": "ПОБЕДЫ",
            "court_time": "КОРТ",
            "language_section": "ЯЗЫК ИНТЕРФЕЙСА",
            "select_language": "Выберите язык",
            "account_management": "УПРАВЛЕНИЕ АККАУНТОМ",
            "personal_data": "Личные данные и NTRP",
            "personal_data_sub": "Правша • Wilson Pro Staff 97 • NTRP 4.5",
            "my_bookings": "Мои бронирования и билеты",
            "my_bookings_sub": "Активные бронирования",
            "match_history": "История матчей и статистика",
            "match_history_sub": "Винрейт, динамика NTRP и результаты",
            "favorite_courts": "Избранные корты",
            "favorite_courts_sub": "Сохранённые клубы и корты",
            "radar_challenges": "Спарринг-радар и вызовы",
            "radar_challenges_sub": "Запросы на игру",
            "support_247": "Служба заботы 24/7",
            "support_sub": "Поддержка",
            "app_preferences": "НАСТРОЙКИ ПРИЛОЖЕНИЯ",
            "ios_haptics": "Тактильный отклик iOS",
            "ios_haptics_sub": "Виброотклик при действиях",
            "dark_mode": "Тёмная тема",
            "dark_mode_sub": "Тёмное оформление интерфейса",
            "logout": "Выйти из аккаунта",
            "version_info": "GET COURT v2.4.0 • Almaty Open 2027 Edition",
            
            // Tournaments
            "tournaments_title": "Турниры и события",
            "filter_global": "Всемирные (ATP/WTA)",
            "filter_kazakhstan": "Казахстан (KTF)",
            "filter_news": "Новости и анонсы",
            "upcoming_events": "Предстоящие турниры",
            "latest_news": "Новости тенниса",
            "prize_pool": "Призовой фонд",
            "location": "Локация",
            "no_tournaments_found": "Нет турниров в этой категории",
            
            // Match History & Analytics
            "match_history_title": "История матчей",
            "match_history_subtitle": "Аналитика и статистика матчей",
            "season_badge": "NTRP 4.5 • СЕЗОН 2026",
            "export_pdf": "Экспорт PDF",
            "export_ready": "Отчёт подготовлен к экспорту",
            "win_rate": "ПРОЦЕНТ ПОБЕД",
            "games_played": "матчей",
            "winning_streak": "победы подряд",
            "ntrp_delta": "Изменение NTRP (30д)",
            "surface_breakdown": "ПОКРЫТИЯ КОРТА",
            "analysis": "Анализ",
            "filter_all_matches": "Все матчи",
            "filter_wins": "Победы",
            "filter_losses": "Поражения",
            "sparring_1v1": "Спарринг 1v1",
            "doubles_tag": "ПАРНЫЙ МАТЧ 2X2",
            "analytics_btn": "Аналитика",
            "rematch_btn": "Реванш",
            "record_match_btn": "Записать счёт матча",
            "match_protocol": "Протокол",
            "aces_breakpoints": "Эйсы: 6 • Брейк-поинты: 4/5",
            "win_badge": "ПОБЕДА",
            "loss_badge": "ПОРАЖЕНИЕ",
            "match_recorded": "Результат матча добавлен",
            "no_matches_found": "Матчей не найдено",
            "record_first_match_hint": "Запишите первый сыгранный матч или измените фильтр.",
            "back": "Назад",
            "more_actions": "Дополнительные действия"
        ],
        "kk": [
            // Tabs
            "home": "Басты бет",
            "courts": "Корттар",
            "radar": "Қарсыластар",
            "profile": "Профиль",
            
            // Home Dashboard
            "home_court": "Басты бет",
            "hello_user": "Сәлем, Аллан!",
            "club_pro": "КЛУБ ПРО",
            "online_count": "ОНЛАЙН: 14",
            "active_game": "АЛДАҒЫ МАТЧ",
            "time_left": "Бүгін · 18:00 – 19:30",
            "qr_pass": "QR-билетті ашу",
            "book_court_btn": "Кортты брондау",
            "book_subtitle": "Бос уақыт слоттары",
            "find_opponent": "Қарсылас табу",
            "radar_subtitle": "Ойыншыларды іздеу",
            "tournaments": "Турнирлер",
            "tournaments_sub": "Торлар мен оқиғалар",
            "coaches": "Тренерлер",
            "coaches_sub": "Жеке жаттығулар",
            "registration": "ТІРКЕУ",
            "tournament_name": "Almaty Open Cup 2027",
            "tournament_desc": "Masters · 18–20 Сәуір · Qazaq Tennis Center",
            "nearby_courts": "Жақын корттар",
            "more": "Барлығы",
            "view_details": "Толығырақ",
            "book_short": "Бронь",
            "opponent_radar": "Қарсыластар радары",
            "opponent_radar_desc": "Сіздің деңгейіңіздегі ойыншылар (4.0 – 4.5)",
            "play": "Шақыру",
            "qr_alert_title": "QR Өткізу",
            "qr_alert_msg": "Сіздің клубтық билетіңіз Almaty Tennis Club (Корт #3) үшін жарамды. Турникетке көрсетіңіз.",
            "qr_turnstile_hint": "Кодты турникет сканеріне көрсетіңіз.",
            "close_pass": "Жабу",
            
            // Radar & Matchmaking
            "player_matchmaker": "ҚАРСЫЛАС ТАҢДАУ",
            "match_radar_title": "Қарсылас табу",
            "find_opponent_title": "Қарсылас табыңыз",
            "scanning_courts": "ОЙЫНШЫЛАРДЫ ІЗДЕУ",
            "finding_players": "Жақын маңдағы қолжетімді ойыншылар ізделуде...",
            "nearby_opponents": "Қолжетімді ойыншылар",
            "challenge": "Шақыру",
            "challenged": "Шақыру жіберілді",
            "available_today": "Бүгін бос",
            "all_surfaces": "Барлық жабындар",
            "no_players_found": "Таңдалған сүзгілер бойынша ойыншылар жоқ",
            "adjust_filters_hint": "Жабын немесе уақыт сүзгілерін өзгертіп көріңіз.",
            "reset_filters": "Сүзгілерді тазарту",
            "refresh_players": "Ойыншылар тізімін жаңарту",
            
            // Courts & Catalog
            "court_catalog": "КОРТТАР КАТАЛОГЫ",
            "search_court_placeholder": "Клубты, кортты немесе ауданды іздеу",
            "filter_all": "Барлығы",
            "filter_clay": "Топырақ",
            "filter_hard": "Хард",
            "filter_indoor": "Жабық",
            "select_time_slot": "Слотты таңдаңыз",
            "available_slots": "Бос слоттар",
            "select_multiple": "Бірнеше слот таңдауға болады",
            "confirm_booking": "Брондауды растау",
            "court_rental": "Кортты жалға алу",
            "amenity_shower": "Душ &\nСауна",
            "amenity_parking": "Тұрақ",
            "amenity_gear": "Инвентарь\nжалға алу",
            "amenity_led": "LED\nЖарық",
            "gear_rental_title": "Доптар & Ракеткалар",
            "gear_rental_desc": "2 Wilson ракеткасы + 3 Babolat добы",
            "details_title": "Детальдар",
            "court_rental_line": "Кортты жалға алу",
            "gear_rental_line": "Инвентарь (2 ракетка + доп жиынтығы)",
            "service_fee": "GET COURT сервистік алымы",
            "free": "Тегін",
            "total_label": "Барлығы:",
            "book_cta": "Брондау",
            "no_favorites": "Таңдаулы корттар жоқ",
            "add_favorites_hint": "Каталогта корттарды таңдаулыларға қосыңыз.",
            "favorite_courts_title": "Таңдаулы корттар",

            // Venue Assistant & FAQ
            "rules_and_venue_faq": "Алаң ережелері және FAQ",
            "faq_cancellation": "Бас тарту шарттары?",
            "faq_indoor_shoes": "Зал аяқ киімі?",
            "faq_split_pay_deadline": "Бөліп төлеу мерзімі?",
            "checking_venue_rules": "Алаң ережелері тексерілуде...",
            "ask_venue_placeholder": "Ережелер, тұрақ, ауа райы туралы сұраңыз...",
            "send_question": "Сұрақ жіберу",
            "retry": "Қайталау",
            
            // Payment & Host / Split
            "payment_mode": "Төлем режимі",
            "host_pays_all": "Толық төлеу",
            "split_payment": "Төлемді ойыншылармен бөлісу",
            "host_summary": "Сіз брондаудың толық құнын төлейсіз.",
            "split_summary": "Бөліп төлеу сұранысы брондаудан кейін жасалады. Сіздің үлесіңіз:",
            "participants_count": "Қатысушылар саны",
            "your_share": "СІЗДІҢ ТӨЛЕЙТІН ҮЛЕСІҢІЗ",
            "split_created": "СПЛИТ ӨТІНІШІ ЖАСАЛДЫ",
            "split_success_desc": "Төлем сілтемесі қатысушыларға дайындалды. Қатысушылар төлемі күтілуде.",
            "role_label": "Рөлі",
            "host_full_role": "Хост (Толық төлем)",
            "host_split_role": "Хост (Сплит — төлем күтілуде)",
            "create_and_share": "Жасау және бөлісу",
            
            // Profile
            "profile_title": "Профиль",
            "player_profile": "ОЙЫНШЫ ПРОФИЛІ",
            "sparring_active": "Спаррингке ашық",
            "seeking_partner": "NTRP 4.5+ деңгейі",
            "rating": "РЕЙТИНГ",
            "matches": "МАТЧТАР",
            "wins": "ЖЕҢІС",
            "court_time": "КОРТ",
            "language_section": "ІНТЕРФЕЙС ТІЛІ",
            "select_language": "Тілді таңдаңыз",
            "account_management": "АККАУНТТЫ БАСҚАРУ",
            "personal_data": "Жеке деректер және NTRP",
            "personal_data_sub": "Оңқай • Wilson Pro Staff 97 • NTRP 4.5",
            "my_bookings": "Менің брондарым мен билеттерім",
            "my_bookings_sub": "Белсенді брондаулар",
            "match_history": "Матчтар тарихы мен статистика",
            "match_history_sub": "Жеңіс пайызы, NTRP өзгерісі және нәтижелер",
            "favorite_courts": "Таңдаулы корттар",
            "favorite_courts_sub": "Сақталған клубтар мен корттар",
            "radar_challenges": "Спарринг-радар және шақырулар",
            "radar_challenges_sub": "Ойын сұраныстары",
            "support_247": "24/7 Қолдау қызметі",
            "support_sub": "Қолдау",
            "app_preferences": "ҚОСЫМША БАПТАУЛАРЫ",
            "ios_haptics": "iOS тактильді кері байланысы",
            "ios_haptics_sub": "Әрекеттер кезіндегі вибро",
            "dark_mode": "Қараңғы режим",
            "dark_mode_sub": "Түнгі интерфейс режимі",
            "logout": "Аккаунттан шығу",
            "version_info": "GET COURT v2.4.0 • Almaty Open 2027 Edition",
            
            // Tournaments
            "tournaments_title": "Турнирлер мен оқиғалар",
            "filter_global": "Әлемдік (ATP/WTA)",
            "filter_kazakhstan": "Қазақстан (KTF)",
            "filter_news": "Жаңалықтар мен анонстар",
            "upcoming_events": "Алдағы турнирлер",
            "latest_news": "Теннис жаңалықтары",
            "prize_pool": "Жүлде қоры",
            "location": "Орны",
            "no_tournaments_found": "Бұл санатта турнирлер жоқ",
            
            // Match History & Analytics
            "match_history_title": "Матчтар тарихы",
            "match_history_subtitle": "Матчтар аналитикасы мен статистикасы",
            "season_badge": "NTRP 4.5 • МАУСЫМ 2026",
            "export_pdf": "PDF экспорт",
            "export_ready": "Есеп экспортқа дайындалды",
            "win_rate": "ЖЕҢІС ПАЙЫЗЫ",
            "games_played": "матч",
            "winning_streak": "қатарынан жеңіс",
            "ntrp_delta": "NTRP өсімі (30к)",
            "surface_breakdown": "КОРТ ЖАБЫНЫ",
            "analysis": "Талдау",
            "filter_all_matches": "Барлық матчтар",
            "filter_wins": "Жеңістер",
            "filter_losses": "Жеңілістер",
            "sparring_1v1": "Спарринг 1v1",
            "doubles_tag": "ЖҰПТЫҚ МАТЧ 2X2",
            "analytics_btn": "Аналитика",
            "rematch_btn": "Реванш",
            "record_match_btn": "Матч есебін жазу",
            "match_protocol": "Хаттама",
            "aces_breakpoints": "Эйстер: 6 • Брейк-поинттер: 4/5",
            "win_badge": "ЖЕҢІС",
            "loss_badge": "ЖЕҢІЛІС",
            "match_recorded": "Матч нәтижесі қосылды",
            "no_matches_found": "Матчтар табылмады",
            "record_first_match_hint": "Алғашқы матч нәтижесін жазыңыз немесе сүзгіні өзгертіңіз.",
            "back": "Артқа",
            "more_actions": "Қосымша әрекеттер"
        ],
        "en": [
            // Tabs
            "home": "Home",
            "courts": "Courts",
            "radar": "Radar",
            "profile": "Profile",
            
            // Home Dashboard
            "home_court": "Home",
            "hello_user": "Hello, Allan!",
            "club_pro": "CLUB PRO",
            "online_count": "ONLINE: 14",
            "active_game": "UPCOMING MATCH",
            "time_left": "Today · 18:00 – 19:30",
            "qr_pass": "Open QR Ticket",
            "book_court_btn": "Book a Court",
            "book_subtitle": "Available slots",
            "find_opponent": "Find a Player",
            "radar_subtitle": "Player discovery",
            "tournaments": "Tournaments",
            "tournaments_sub": "Brackets & events",
            "coaches": "Coaches",
            "coaches_sub": "Private sessions",
            "registration": "REGISTRATION",
            "tournament_name": "Almaty Open Cup 2027",
            "tournament_desc": "Masters · April 18–20 · Qazaq Tennis Center",
            "nearby_courts": "Nearby Courts",
            "more": "See All",
            "view_details": "View Details",
            "book_short": "Book",
            "opponent_radar": "Opponent Radar",
            "opponent_radar_desc": "Players matching your level (4.0 – 4.5)",
            "play": "Challenge",
            "qr_alert_title": "QR Pass",
            "qr_alert_msg": "Your club pass is valid for Almaty Tennis Club (Court #3). Present at turnstile.",
            "qr_turnstile_hint": "Present this code at the turnstile scanner.",
            "close_pass": "Close Pass",
            
            // Radar & Matchmaking
            "player_matchmaker": "PLAYER MATCHMAKING",
            "match_radar_title": "Find an Opponent",
            "find_opponent_title": "Find Your Next Opponent",
            "scanning_courts": "SEARCHING PLAYERS",
            "finding_players": "Finding available players nearby...",
            "nearby_opponents": "Available Players",
            "challenge": "Challenge",
            "challenged": "Challenged",
            "available_today": "Available Today",
            "all_surfaces": "All Surfaces",
            "no_players_found": "No players matching your preferences right now.",
            "adjust_filters_hint": "Try expanding your surface or availability filters.",
            "reset_filters": "Reset Filters",
            "refresh_players": "Refresh Players",
            
            // Courts & Catalog
            "court_catalog": "COURT CATALOG",
            "search_court_placeholder": "Search club, court or area",
            "filter_all": "All",
            "filter_clay": "Clay",
            "filter_hard": "Hard",
            "filter_indoor": "Indoor",
            "select_time_slot": "Select time slot",
            "available_slots": "Available Slots",
            "select_multiple": "Select one or more slots",
            "confirm_booking": "Confirm Booking",
            "court_rental": "Court Rental",
            "amenity_shower": "Shower &\nSauna",
            "amenity_parking": "Parking",
            "amenity_gear": "Gear\nRental",
            "amenity_led": "LED\nLights",
            "gear_rental_title": "Balls & Racket Rental",
            "gear_rental_desc": "2 Wilson rackets + 3 Babolat balls",
            "details_title": "Price Breakdown",
            "court_rental_line": "Court Rental",
            "gear_rental_line": "Equipment (2 rackets + balls)",
            "service_fee": "GET COURT Service Fee",
            "free": "Free",
            "total_label": "Total:",
            "book_cta": "Book Court",
            "no_favorites": "No Favorite Courts",
            "add_favorites_hint": "Add courts to your favorites in the catalog.",
            "favorite_courts_title": "Favorite Courts",

            // Venue Assistant & FAQ
            "rules_and_venue_faq": "Rules & Venue FAQ",
            "faq_cancellation": "Cancellation policy?",
            "faq_indoor_shoes": "Indoor shoe rules?",
            "faq_split_pay_deadline": "Split-pay deadline?",
            "checking_venue_rules": "Checking venue rules...",
            "ask_venue_placeholder": "Ask about rules, parking, rain...",
            "send_question": "Send question",
            "retry": "Retry",
            
            // Payment & Host / Split
            "payment_mode": "Payment Option",
            "host_pays_all": "Pay in Full",
            "split_payment": "Split Payment",
            "host_summary": "You pay the complete booking amount upfront.",
            "split_summary": "A split request is created on booking. Your individual share:",
            "participants_count": "Number of Participants",
            "your_share": "YOUR SHARE TO PAY",
            "split_created": "SPLIT REQUEST CREATED",
            "split_success_desc": "Payment invite generated for participants. Awaiting participant contributions.",
            "role_label": "Payment Status",
            "host_full_role": "Paid in Full (Host)",
            "host_split_role": "Split Requested (Pending Contributions)",
            "create_and_share": "Create & Share",
            
            // Profile
            "profile_title": "Profile",
            "player_profile": "PLAYER PROFILE",
            "sparring_active": "Available for sparring",
            "seeking_partner": "NTRP 4.5+ level",
            "rating": "RATING",
            "matches": "MATCHES",
            "wins": "WINS",
            "court_time": "COURT TIME",
            "language_section": "INTERFACE LANGUAGE",
            "select_language": "Choose language",
            "account_management": "ACCOUNT MANAGEMENT",
            "personal_data": "Personal Data & NTRP",
            "personal_data_sub": "Right-handed • Wilson Pro Staff 97 • NTRP 4.5",
            "my_bookings": "My Bookings & Tickets",
            "my_bookings_sub": "Active reservations",
            "match_history": "Match History & Stats",
            "match_history_sub": "Win rate, NTRP progress, and match results",
            "favorite_courts": "Favorite Courts",
            "favorite_courts_sub": "Your saved clubs and courts",
            "radar_challenges": "Sparring Radar & Challenges",
            "radar_challenges_sub": "Match requests",
            "support_247": "24/7 Support Service",
            "support_sub": "Customer support",
            "app_preferences": "APP PREFERENCES",
            "ios_haptics": "iOS Haptic Feedback",
            "ios_haptics_sub": "Vibration on booking",
            "dark_mode": "Dark Theme",
            "dark_mode_sub": "Dark interface appearance",
            "logout": "Log Out",
            "version_info": "GET COURT v2.4.0 • Almaty Open 2027 Edition",
            
            // Tournaments
            "tournaments_title": "Tournaments & Events",
            "filter_global": "Global (ATP/WTA)",
            "filter_kazakhstan": "Kazakhstan (KTF)",
            "filter_news": "News & Announcements",
            "upcoming_events": "Upcoming Tournaments",
            "latest_news": "Tennis News",
            "prize_pool": "Prize Money",
            "location": "Location",
            "no_tournaments_found": "No tournaments in this category",
            
            // Match History & Analytics
            "match_history_title": "Match History",
            "match_history_subtitle": "Match Analytics & Statistics",
            "season_badge": "NTRP 4.5 • SEASON 2026",
            "export_pdf": "Export PDF",
            "export_ready": "Report prepared for export",
            "win_rate": "WIN RATE",
            "games_played": "matches",
            "winning_streak": "win streak",
            "ntrp_delta": "NTRP Delta (30d)",
            "surface_breakdown": "COURT SURFACE BREAKDOWN",
            "analysis": "Analysis",
            "filter_all_matches": "All Matches",
            "filter_wins": "Wins",
            "filter_losses": "Losses",
            "sparring_1v1": "1v1 Sparring",
            "doubles_tag": "2v2 DOUBLES",
            "analytics_btn": "Analytics",
            "rematch_btn": "Rematch",
            "record_match_btn": "Record Match Score",
            "match_protocol": "Protocol",
            "aces_breakpoints": "Aces: 6 • Breakpoints: 4/5",
            "win_badge": "WIN",
            "loss_badge": "LOSS",
            "match_recorded": "Match result recorded",
            "no_matches_found": "No matches found",
            "record_first_match_hint": "Record your first match or adjust the active filter.",
            "back": "Back",
            "more_actions": "More actions"
        ]
    ]
}
