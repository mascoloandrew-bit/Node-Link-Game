//
//  ConstraintsHelper.swift
//  DEPCore
//
//  Created by Brendan Wesolowski on 12/13/17.
//  Copyright © 2017 DEP. All rights reserved.
//

import Foundation
import UIKit

extension UIView {
    func anchor(toSuper layoutGuide: UILayoutGuide, anchorConstants: UIEdgeInsets = .zero, sizeConstants: CGSize = .zero) {
        
        self.anchor(topAnchor: layoutGuide.topAnchor, rightAnchor: layoutGuide.rightAnchor, bottomAnchor: layoutGuide.bottomAnchor, leftAnchor: layoutGuide.leftAnchor, anchorConstants: anchorConstants, sizeConstants: sizeConstants)
        
    }
    
    func anchor(toSuper view: UIView, anchorConstants: UIEdgeInsets = .zero) {
        self.anchor(topAnchor: view.topAnchor, rightAnchor: view.rightAnchor, bottomAnchor: view.bottomAnchor, leftAnchor: view.leftAnchor, anchorConstants: anchorConstants)
    }
    
    func anchor(centerXAnchor: NSLayoutXAxisAnchor?, centerYAnchor: NSLayoutYAxisAnchor?, offset: CGPoint = .zero, sizeConstants: CGSize = .zero) {
        self.translatesAutoresizingMaskIntoConstraints = false
        
        if let cx = centerXAnchor {
            self.centerXAnchor.constraint(equalTo: cx, constant: offset.x).isActive = true
        }
        
        if let cy = centerYAnchor {
            self.centerYAnchor.constraint(equalTo: cy, constant: offset.y).isActive = true
        }
        
        if sizeConstants.width > 0 {
            self.widthAnchor.constraint(equalToConstant: sizeConstants.width).isActive = true
        }
        
        if sizeConstants.height > 0 {
            self.heightAnchor.constraint(equalToConstant: sizeConstants.height).isActive = true
        }
    }

    func anchor(topAnchor: NSLayoutYAxisAnchor?,
                rightAnchor: NSLayoutXAxisAnchor?,
                bottomAnchor: NSLayoutYAxisAnchor?,
                leftAnchor: NSLayoutXAxisAnchor?,
                anchorConstants: UIEdgeInsets = .zero,
                sizeConstants: CGSize = .zero) {
        
        anchor(topAnchor: topAnchor,
               rightAnchor: rightAnchor,
               bottomAnchor: bottomAnchor,
               leftAnchor: leftAnchor,
               topConstant: anchorConstants.top,
               rightConstant: anchorConstants.right,
               bottomConstant: anchorConstants.bottom,
               leftConstant: anchorConstants.left,
               widthConstant: sizeConstants.width,
               heightConstant: sizeConstants.height)
    }
    
    func anchor(topAnchor: NSLayoutYAxisAnchor?,
                rightAnchor: NSLayoutXAxisAnchor?,
                bottomAnchor: NSLayoutYAxisAnchor?,
                leftAnchor: NSLayoutXAxisAnchor?,
                topConstant: CGFloat = 0,
                rightConstant: CGFloat = 0,
                bottomConstant: CGFloat = 0,
                leftConstant: CGFloat = 0,
                widthConstant: CGFloat = 0,
                heightConstant: CGFloat = 0) {
        
        self.translatesAutoresizingMaskIntoConstraints = false
        
        if let tA = topAnchor {
            self.topAnchor.constraint(equalTo: tA, constant: topConstant).isActive = true
        }
        
        if let rA = rightAnchor {
            self.rightAnchor.constraint(equalTo: rA, constant: -rightConstant).isActive = true
        }
        
        if let bA = bottomAnchor {
            self.bottomAnchor.constraint(equalTo: bA, constant: -bottomConstant).isActive = true
        }
        
        if let lA = leftAnchor {
            self.leftAnchor.constraint(equalTo: lA, constant: leftConstant).isActive = true
        }
        
        if widthConstant > 0 {
            self.widthAnchor.constraint(equalToConstant: widthConstant).isActive = true
        }
        
        if heightConstant > 0 {
            self.heightAnchor.constraint(equalToConstant: heightConstant).isActive = true
        }
    }
    
    func constrain(toView view: UIView, lead: CGFloat? = nil, trail: CGFloat? = nil, top: CGFloat? = nil, bottom: CGFloat? = nil) -> [NSLayoutConstraint] {
        translatesAutoresizingMaskIntoConstraints = false
        var constraints: [NSLayoutConstraint] = []
        if let lead = lead {
            constraints.append(NSLayoutConstraint(item: self, attribute: .leading, relatedBy: .equal, toItem: view, attribute: .leading, multiplier: 1, constant: lead))
        }
        if let trail = trail {
            constraints.append(NSLayoutConstraint(item: self, attribute: .trailing, relatedBy: .equal, toItem: view, attribute: .trailing, multiplier: 1, constant: trail))
        }
        if let top = top {
            constraints.append(NSLayoutConstraint(item: self, attribute: .top, relatedBy: .equal, toItem: view, attribute: .top, multiplier: 1, constant: top))
        }
        if let bottom = bottom {
            constraints.append(NSLayoutConstraint(item: self, attribute: .bottom, relatedBy: .equal, toItem: view, attribute: .bottom, multiplier: 1, constant: bottom))
        }
        return constraints
    }
    
    func constrain(height: CGFloat? = nil, hPriority: Float = 1000, width: CGFloat? = nil, wPriority: Float = 1000, aspRatio: CGFloat? = nil) -> [NSLayoutConstraint] {
        translatesAutoresizingMaskIntoConstraints = false
        var constraints: [NSLayoutConstraint] = []
        if let height = height {
            let heightConstr = NSLayoutConstraint(item: self, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: height)
            heightConstr.priority = UILayoutPriority(rawValue: hPriority)
            constraints.append(heightConstr)
        }
        if let width = width {
            let widthConstr = NSLayoutConstraint(item: self, attribute: .width, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: width)
            widthConstr.priority = UILayoutPriority(rawValue: wPriority)
            constraints.append(widthConstr)
        }
        if let aspRatio = aspRatio {
            let aspRatioConstr = NSLayoutConstraint(item: self, attribute: .width, relatedBy: .equal, toItem: self, attribute: .height, multiplier: aspRatio, constant: 0)
            constraints.append(aspRatioConstr)
        }
        return constraints
    }
}
