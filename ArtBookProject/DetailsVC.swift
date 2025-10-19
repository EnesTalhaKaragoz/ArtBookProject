//
//  DetailsVC.swift
//  ArtBookProject
//
//  Created by Enes Talha Karagoz on 3.04.2025.
//

import UIKit
import CoreData

class DetailsVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameText: UITextField!
    @IBOutlet weak var artistText: UITextField!
    @IBOutlet weak var yearText: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    var chosenPainting = ""
    var chosenPaintingID : UUID?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
      
        if chosenPainting != "" {
            
            saveButton.isHidden = true
                
            //Core Data
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "Paintings")
            
            let idString = chosenPaintingID?.uuidString
            fetchRequest.predicate = NSPredicate(format: "id == %@", idString!)
            fetchRequest.returnsObjectsAsFaults = false
            do {
              let results = try context.fetch(fetchRequest)
                if results.count > 0 {
                    
                    for results in results {
                        if let name = results.value(forKey: "name") as? String {
                            nameText.text = name
                        }
                        if let artist = results.value(forKey: "artist") as? String {
                            artistText.text = artist
                        }
                        if let year = results.value(forKey: "year") as? Int {
                            yearText.text = String(year)
                        }
                        if let imageData = results.value(forKey: "image") as? Data {
                            let image = UIImage(data: imageData)!
                            imageView.image = image
                        }
                    }
                }
            } catch {
                print("error")
            }
        }else {
            saveButton.isHidden = false
            saveButton.isEnabled = false
            nameText.text = ""
            artistText.text = ""
            yearText.text = ""
        }
        //Recogneizer
        
        let gestureRecogneizer = UITapGestureRecognizer(target: self, action: #selector(closeKeyboard))
        view.addGestureRecognizer(gestureRecogneizer)
        
        imageView.isUserInteractionEnabled = true
        let imageTapRecognizer = UITapGestureRecognizer(target: self, action: #selector(openImagePicker))
        imageView.addGestureRecognizer(imageTapRecognizer)
    }
    @objc func openImagePicker() {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self
        imagePickerController.sourceType = .photoLibrary
        imagePickerController.allowsEditing = true
        present(imagePickerController, animated: true)
    }
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        imageView.image = info[.editedImage] as? UIImage
        saveButton.isEnabled = true
        self.dismiss(animated: true)
    }
            @objc func closeKeyboard() {
                self.view.endEditing(true)
    }
    @IBAction func saveButtonClicked(_ sender: Any) {
        let appDelegated = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegated.persistentContainer.viewContext
        
        let newPainting = NSEntityDescription.insertNewObject(forEntityName: "Paintings", into: context)
        
        newPainting.setValue(nameText.text, forKey: "name")
        newPainting.setValue(artistText.text, forKey: "artist")
        if let year = Int(yearText.text!) {
            newPainting.setValue(year, forKey: "year")
        }
        newPainting.setValue(UUID(), forKey: "id")
        let data = imageView.image?.jpegData(compressionQuality: 0.8)
        newPainting.setValue(data, forKey: "image")
        
        do{
            try context.save()
            print("success")
        } catch {
            print("error")
        }
        
        NotificationCenter.default.post(name: NSNotification.Name("newData"), object: nil)
        
        self.navigationController?.popViewController(animated: true)
        
    }
    

}
