import UIKit

/// Header and cells share the same trailing column widths and margins.
final class QuoteColumns: UIStackView {
    init(stock: UIView, price: UIView, change: UIView) {
        super.init(frame: .zero)
        axis = .horizontal
        alignment = .center
        spacing = 6
        isLayoutMarginsRelativeArrangement = true
        directionalLayoutMargins = .init(top: 0, leading: 16, bottom: 0, trailing: 16)
        [stock, price, change].forEach(addArrangedSubview)
        NSLayoutConstraint.activate([
            price.widthAnchor.constraint(equalToConstant: 86),
            change.widthAnchor.constraint(equalToConstant: 86)
        ])
    }

    required init(coder: NSCoder) { fatalError("Programmatic view") }

    static func header() -> QuoteColumns {
        let labels = ["종목", "현재가", "등락률"].map { text in
            let label = UILabel()
            label.text = text
            label.font = .systemFont(ofSize: 13)
            label.textColor = .lightGray
            label.accessibilityTraits.insert(.header)
            return label
        }
        labels[1].textAlignment = .right
        labels[2].textAlignment = .right
        return QuoteColumns(stock: labels[0], price: labels[1], change: labels[2])
    }
}

final class StockQuoteCell: UITableViewCell {
    static let reuseID = "StockQuoteCell"
    private let ticker = UILabel()
    private let company = UILabel()
    private let price = UILabel()
    private let change = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .black
        selectionStyle = .none
        ticker.font = .boldSystemFont(ofSize: 15)
        company.font = .systemFont(ofSize: 12)
        company.textColor = .lightGray
        let names = UIStackView(arrangedSubviews: [ticker, company])
        names.axis = .vertical
        names.spacing = 2
        price.font = .monospacedDigitSystemFont(ofSize: 16, weight: .semibold)
        price.textAlignment = .right
        change.font = .monospacedDigitSystemFont(ofSize: 13, weight: .semibold)
        change.textAlignment = .center
        change.layer.cornerRadius = 12
        change.clipsToBounds = true
        for label in [price, change] {
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.7
        }
        let columns = QuoteColumns(stock: names, price: price, change: change)
        contentView.addSubview(columns)
        columns.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            columns.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            columns.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            columns.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            change.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    required init?(coder: NSCoder) { fatalError("Programmatic cell") }

    func configure(stock: Stock, quote: QuoteUpdate?) {
        ticker.text = stock.ticker
        company.text = stock.name
        let value = quote?.ticker == stock.ticker ? quote : nil
        price.text = value?.price.formatted(.currency(code: "USD").locale(Locale(identifier: "en_US"))) ?? "—"
        let rate = value?.changePercent
        let number = rate?.formatted(.number.locale(Locale(identifier: "en_US")).precision(.fractionLength(2)))
        let color: UIColor
        switch rate {
        case let rate? where rate > 0:
            change.text = "▲ +" + (number ?? "") + "%"
            color = .systemGreen
        case let rate? where rate < 0:
            change.text = "▼ " + (number ?? "") + "%"
            color = .systemRed
        default:
            change.text = number.map { $0 + "%" } ?? "—"
            color = .lightGray
        }
        change.textColor = color
        change.backgroundColor = color.withAlphaComponent(0.18)
        accessibilityLabel = [stock.name, stock.ticker, price.text, change.text].compactMap { $0 }.joined(separator: ", ")
    }
}
