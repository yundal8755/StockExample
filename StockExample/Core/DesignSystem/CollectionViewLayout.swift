//
//  CollectionViewLayoutSection.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit

enum CollectionViewLayout {
    
    enum HomeCollection {
        
        // 추가해야함
        static func nasdaq100() {}
        
        static func watchList() -> NSCollectionLayoutSection {
            let itemSize = NSCollectionLayoutSize( widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(120) )
            let groupSize = NSCollectionLayoutSize( widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(120) )
            
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            
            return section
        }
        
        static func topMovers() -> NSCollectionLayoutSection {
            let itemSize = NSCollectionLayoutSize( widthDimension: .fractionalWidth(0.5), heightDimension: .absolute(120) )
            let groupSize = NSCollectionLayoutSize( widthDimension: .fractionalWidth(0.5), heightDimension: .absolute(120) )
            
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            
            return section
        }
    }
}
