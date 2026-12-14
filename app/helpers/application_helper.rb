module ApplicationHelper
  def og_image_url
    %w[ogp.png logo.png].each do |asset_name|
      asset_path = Rails.root.join("app/assets/images", asset_name)
      return image_url(asset_name) if asset_path.exist?
    end

    public_ogp = Rails.root.join("public/ogp.png")
    return "#{request.base_url}/ogp.png" if public_ogp.exist?

    nil
  end

  def default_meta_tags
    image = og_image_url

    meta = {
      site: "キミが幹事だ！",
      title: "ちょうどいい中間駅とお店をひとまとめに | 集合スポット決定ツール",
      reverse: true,
      charset: "utf-8",
      description: "みんなの出発駅から、ちょうどいい中間駅とお店をひとまとめに。参加メンバーの駅を入れるだけで、全員が無理なく集まれる中間駅と周辺のおすすめ店舗を自動ピックアップし、LINEでそのまま共有できます。",
      keywords: ["中間駅", "中間駅 検索", "集合場所 決め方", "中間駅 飲み会", "キミが幹事だ", "幹事 ツール", "集合スポット 算出", "真ん中の駅"],
      canonical: request.original_url,
      separator: " | ",
      og: {
        site_name: "キミが幹事だ！",
        title: :title,
        description: :description,
        type: "website",
        url: request.original_url,
        locale: "ja_JP"
      },
      twitter: {
        card: "summary_large_image",
        site: "@kimi_ga_kanji",
        title: :title,
        description: :description
      }
    }

    if image.present?
      meta[:og][:image] = image
      meta[:twitter][:image] = image
    end

    meta
  end

  def structured_data_json_ld
    data = {
      "@context" => "https://schema.org",
      "@type" => "WebApplication",
      "name" => "キミが幹事だ！",
      "alternateName" => "Kimi ga Kanji da",
      "url" => root_url,
      "description" => "みんなの出発駅から、ちょうどいい中間駅とお店をひとまとめに。参加メンバーの駅を入れるだけで中間駅と周辺店舗を自動提案する幹事支援ツール。",
      "applicationCategory" => "UtilitiesApplication",
      "operatingSystem" => "All",
      "browserRequirements" => "Requires JavaScript",
      "offers" => {
        "@type" => "Offer",
        "price" => "0",
        "priceCurrency" => "JPY"
      },
      "featureList" => [
        "複数人の出発駅からちょうどいい中間駅を自動算出",
        "中間駅周辺のGoogleマップ店舗・居酒屋おすすめ提案",
        "LINE・SNSへのワンタップ共有機能"
      ]
    }
    data["logo"] = og_image_url if og_image_url.present?
    data.to_json.html_safe
  end
end
