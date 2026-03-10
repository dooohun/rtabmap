//
//  MainTabBarController.swift
//  RTABMapApp
//

import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Tab bar appearance
        tabBar.tintColor = UIColor(named: "AccentColor")
        tabBar.unselectedItemTintColor = .gray
        tabBar.barTintColor = UIColor(red: 0.051, green: 0.106, blue: 0.165, alpha: 1.0)
        tabBar.isTranslucent = false

        // Tab 1: Scan (always load — ScanViewController handles LiDAR absence internally)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let scanVC = storyboard.instantiateViewController(withIdentifier: "ScanViewController")
        scanVC.tabBarItem = UITabBarItem(
            title: "Scan",
            image: UIImage(systemName: "camera.viewfinder"),
            selectedImage: UIImage(systemName: "camera.viewfinder")
        )

        // Tab 2: Buildings
        let buildingListVC = BuildingListViewController()
        let buildingNav = UINavigationController(rootViewController: buildingListVC)
        buildingNav.tabBarItem = UITabBarItem(
            title: "Buildings",
            image: UIImage(systemName: "building.2"),
            selectedImage: UIImage(systemName: "building.2.fill")
        )

        viewControllers = [scanVC, buildingNav]
    }
}
