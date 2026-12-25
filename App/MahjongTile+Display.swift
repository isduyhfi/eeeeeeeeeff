import Foundation

extension MahjongTile {
    var displayName: String {
        switch self {
        case .wan1: return "一万"; case .wan2: return "二万"; case .wan3: return "三万"
        case .wan4: return "四万"; case .wan5: return "五万"; case .wan6: return "六万"
        case .wan7: return "七万"; case .wan8: return "八万"; case .wan9: return "九万"
        case .tong1: return "一筒"; case .tong2: return "二筒"; case .tong3: return "三筒"
        case .tong4: return "四筒"; case .tong5: return "五筒"; case .tong6: return "六筒"
        case .tong7: return "七筒"; case .tong8: return "八筒"; case .tong9: return "九筒"
        case .tiao1: return "一条"; case .tiao2: return "二条"; case .tiao3: return "三条"
        case .tiao4: return "四条"; case .tiao5: return "五条"; case .tiao6: return "六条"
        case .tiao7: return "七条"; case .tiao8: return "八条"; case .tiao9: return "九条"
        case .dong: return "东风"; case .nan: return "南风"; case .xi: return "西风"
        case .bei: return "北风"; case .zhong: return "红中"; case .fa: return "发财"
        case .bai: return "白板"
        }
    }
}
