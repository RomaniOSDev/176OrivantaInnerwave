//
//  PhraseLibrary.swift
//  176OrivantaInnerwave
//

import Foundation

enum PhraseLibrary {
    static let categories: [PhraseCategoryContent] = [
        PhraseCategoryContent(
            id: "greetings",
            title: "Greetings",
            phrases: [
                PhraseLine(id: "g1", text: "Hello", translation: "A general friendly greeting."),
                PhraseLine(id: "g2", text: "Good morning", translation: "A polite morning greeting."),
                PhraseLine(id: "g3", text: "Nice to meet you", translation: "Said when meeting someone new."),
                PhraseLine(id: "g4", text: "How are you?", translation: "A common small-talk question."),
                PhraseLine(id: "g5", text: "Thank you", translation: "Express gratitude."),
                PhraseLine(id: "g6", text: "Please", translation: "Polite request helper."),
                PhraseLine(id: "g7", text: "Goodbye", translation: "A polite farewell.")
            ]
        ),
        PhraseCategoryContent(
            id: "directions",
            title: "Directions",
            phrases: [
                PhraseLine(id: "d1", text: "Where is the station?", translation: "Ask for a transit hub."),
                PhraseLine(id: "d2", text: "How do I get to the airport?", translation: "Ask for airport directions."),
                PhraseLine(id: "d3", text: "Is it far?", translation: "Ask about distance."),
                PhraseLine(id: "d4", text: "Turn left", translation: "Basic navigation cue."),
                PhraseLine(id: "d5", text: "Turn right", translation: "Basic navigation cue."),
                PhraseLine(id: "d6", text: "Straight ahead", translation: "Continue forward."),
                PhraseLine(id: "d7", text: "Stop here, please", translation: "Ask a driver to stop.")
            ]
        ),
        PhraseCategoryContent(
            id: "food",
            title: "Food & Dining",
            phrases: [
                PhraseLine(id: "f1", text: "A table for two, please", translation: "Restaurant seating request."),
                PhraseLine(id: "f2", text: "The menu, please", translation: "Ask to see options."),
                PhraseLine(id: "f3", text: "Water, please", translation: "Request drinking water."),
                PhraseLine(id: "f4", text: "I am vegetarian", translation: "Dietary preference."),
                PhraseLine(id: "f5", text: "The bill, please", translation: "Ask to pay."),
                PhraseLine(id: "f6", text: "Is service included?", translation: "Ask about tipping."),
                PhraseLine(id: "f7", text: "It was delicious", translation: "Compliment the meal.")
            ]
        ),
        PhraseCategoryContent(
            id: "shopping",
            title: "Shopping",
            phrases: [
                PhraseLine(id: "s1", text: "How much is this?", translation: "Ask the price."),
                PhraseLine(id: "s2", text: "Do you take cards?", translation: "Payment method question."),
                PhraseLine(id: "s3", text: "Can I try this on?", translation: "Clothing fitting request."),
                PhraseLine(id: "s4", text: "Do you have another size?", translation: "Ask for sizing options."),
                PhraseLine(id: "s5", text: "I will take it", translation: "Confirm purchase intent."),
                PhraseLine(id: "s6", text: "A receipt, please", translation: "Ask for proof of purchase."),
                PhraseLine(id: "s7", text: "Is there a discount?", translation: "Ask about promotions.")
            ]
        ),
        PhraseCategoryContent(
            id: "emergency",
            title: "Emergencies",
            phrases: [
                PhraseLine(id: "e1", text: "Help!", translation: "Call for assistance."),
                PhraseLine(id: "e2", text: "Please call the police", translation: "Request law enforcement."),
                PhraseLine(id: "e3", text: "I need a doctor", translation: "Request medical help."),
                PhraseLine(id: "e4", text: "I am lost", translation: "Explain disorientation."),
                PhraseLine(id: "e5", text: "Where is the nearest hospital?", translation: "Ask for medical facility."),
                PhraseLine(id: "e6", text: "It is an emergency", translation: "Signal urgency."),
                PhraseLine(id: "e7", text: "I lost my passport", translation: "Travel document issue.")
            ]
        ),
        PhraseCategoryContent(
            id: "transport",
            title: "Transport",
            phrases: [
                PhraseLine(id: "t1", text: "One ticket, please", translation: "Purchase a single ticket."),
                PhraseLine(id: "t2", text: "Which platform?", translation: "Ask for train platform."),
                PhraseLine(id: "t3", text: "Does this go to the center?", translation: "Confirm route."),
                PhraseLine(id: "t4", text: "I have a reservation", translation: "Check-in phrase."),
                PhraseLine(id: "t5", text: "Where do I pick up luggage?", translation: "Baggage claim help."),
                PhraseLine(id: "t6", text: "What time is departure?", translation: "Schedule inquiry."),
                PhraseLine(id: "t7", text: "Is this seat taken?", translation: "Ask before sitting.")
            ]
        )
    ]
}
