import SpriteKit
import UIKit

enum SpriteAssets {
    private static func texture(_ encoded: String) -> SKTexture {
        let data = Data(base64Encoded: encoded)!
        let image = UIImage(data: data)!
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        return texture
    }

    static let player = texture("iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAABL0lEQVR4nO2ZMQ4BQRSGEZVNHEMUWtGonELiBDRKcQJRamg1EqdQaUSr4hyU6BUzkjez3ybv/9rJ7H75897s2916LTO97foTWr/NFvXcDiEa5M2rgAKgBWiS91+s52OUfSa4rwAFQAvQNFNf8NJ9m/YXiTz+xX0FKABagCb5GfBLMVoGn+vP08o0N1hxXwEKgBagyT5336eDYI93dhd9DyBRALQAjbn/Yj1uJfcZ4b4CFAAtQJP9XWB8bgXXj8NXboUg7itAAdACNMmfsda5oOx3A/cVoABoARp9DyBvXgUUAC1Ak7z/+pONaQ64HuaaA8pEAdACNOZ+i/V8rKet+624rwAFQAvQKABagEYB0AI05v8C7cce3W/FfQUoAFqARgHQAjQKgBYQQgghhKD4Al9fMH2FIAxMAAAAAElFTkSuQmCC"),
    static let platform = texture("iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAAaklEQVR4nO3SMQ2AQAAEwYcgExGIokcWCqhBBdniZxRsLjcGADCr5Tj3t44orXVAzQB1QM0AdUDNAHVAbXuuu25ITf8AA9QBNQPUATUD1AE1A9QBNQPUATUD1AE1A9QBAAAAAAAAAAB/+wAm/AUsVkXuswAAAABJRU5ErkJggg=="),
    static let hazard = texture("iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAA3klEQVR4nO2UwQ3CMBTFEsbixgoMygrcWAvuIPFUpYkL3772UMv6L70t5nY5P799v94ffZVLa62dVv7siBiAFqCZvre0+cTsN6H8BRiAFqDZfV+jm0/s/SaUvwAD0AI0w3uavfnE6JtQ/gIMQAvQbN4PvfnE1jeh/AUYgBagiXs5+uYT6U0ofwEGoAVoPvbx65tPvL8J5S/AALQATf/3zSfKX4ABaAEaA9ACNAagBWgMQAvQGIAWoDEALUBjAFqAxgC0AI0BaAEaA9ACNAagBWgMQAvQGIAWEBEREaF4Ae6qHpHMBsQbAAAAAElFTkSuQmCC")
}
