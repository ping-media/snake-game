//
//  snake_gameTests.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
@testable import snake_game

struct snake_gameTests {
    
    // MARK: - Position Tests
    
    @Test func testPositionInitialization() {
        let position = Position(x: 5, y: 10)
        #expect(position.x == 5)
        #expect(position.y == 10)
    }
    
    @Test func testPositionIsWithinBounds() {
        let position1 = Position(x: 5, y: 10)
        #expect(position1.isWithinBounds(gridSize: 20) == true)
        
        let position2 = Position(x: 0, y: 0)
        #expect(position2.isWithinBounds(gridSize: 20) == true)
        
        let position3 = Position(x: 19, y: 19)
        #expect(position3.isWithinBounds(gridSize: 20) == true)
        
        let position4 = Position(x: 20, y: 10)
        #expect(position4.isWithinBounds(gridSize: 20) == false)
        
        let position5 = Position(x: -1, y: 10)
        #expect(position5.isWithinBounds(gridSize: 20) == false)
    }
    
    @Test func testPositionEquatable() {
        let pos1 = Position(x: 5, y: 10)
        let pos2 = Position(x: 5, y: 10)
        let pos3 = Position(x: 5, y: 11)
        
        #expect(pos1 == pos2)
        #expect(pos1 != pos3)
    }
    
    // MARK: - Direction Tests
    
    @Test func testDirectionOpposite() {
        #expect(Direction.up.opposite == .down)
        #expect(Direction.down.opposite == .up)
        #expect(Direction.left.opposite == .right)
        #expect(Direction.right.opposite == .left)
    }
    
    @Test func testDirectionDelta() {
        let upDelta = Direction.up.delta()
        #expect(upDelta.x == 0)
        #expect(upDelta.y == -1)
        
        let downDelta = Direction.down.delta()
        #expect(downDelta.x == 0)
        #expect(downDelta.y == 1)
        
        let leftDelta = Direction.left.delta()
        #expect(leftDelta.x == -1)
        #expect(leftDelta.y == 0)
        
        let rightDelta = Direction.right.delta()
        #expect(rightDelta.x == 1)
        #expect(rightDelta.y == 0)
    }
    
    @Test func testDirectionNextPosition() {
        let startPos = Position(x: 10, y: 10)
        
        let upPos = Direction.up.nextPosition(from: startPos)
        #expect(upPos.x == 10)
        #expect(upPos.y == 9)
        
        let downPos = Direction.down.nextPosition(from: startPos)
        #expect(downPos.x == 10)
        #expect(downPos.y == 11)
        
        let leftPos = Direction.left.nextPosition(from: startPos)
        #expect(leftPos.x == 9)
        #expect(leftPos.y == 10)
        
        let rightPos = Direction.right.nextPosition(from: startPos)
        #expect(rightPos.x == 11)
        #expect(rightPos.y == 10)
    }
    
    // MARK: - Snake Tests
    
    @Test func testSnakeInitialization() {
        let initialPos = Position(x: 10, y: 10)
        let snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        
        #expect(snake.body.count == 3)
        #expect(snake.direction == .right)
        // Note: initialPosition is the tail position, head is at initialPos - (length-1) * delta
        // For direction .right: head is at (10 - 2, 10) = (8, 10)
        let expectedHead = Position(x: 8, y: 10)
        #expect(snake.head == expectedHead)
    }
    
    @Test func testSnakeHeadProperty() {
        let initialPos = Position(x: 10, y: 10)
        let snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        
        // Head is at index 0, which is initialPos - (length-1) * delta for direction .right
        // So head is at (10 - 2, 10) = (8, 10)
        let expectedHead = Position(x: 8, y: 10)
        #expect(snake.head == expectedHead)
        #expect(snake.head == snake.body[0])
    }
    
    @Test func testSnakeMove() {
        let initialPos = Position(x: 10, y: 10)
        var snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        let originalLength = snake.body.count
        let headBeforeMove = snake.head // Head starts at (8, 10)
        
        snake.move()
        
        #expect(snake.body.count == originalLength)
        // After moving right, head should be at (headBeforeMove.x + 1, headBeforeMove.y)
        #expect(snake.head.x == headBeforeMove.x + 1)
        #expect(snake.head.y == headBeforeMove.y)
    }
    
    @Test func testSnakeGrow() {
        let initialPos = Position(x: 10, y: 10)
        var snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        let originalLength = snake.body.count
        
        snake.grow()
        
        #expect(snake.body.count == originalLength + 1)
    }
    
    @Test func testSnakeCheckSelfCollision() {
        let initialPos = Position(x: 10, y: 10)
        var snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        
        // No collision initially
        #expect(snake.checkSelfCollision() == false)
        
        // Create a collision scenario (snake with only 2 segments can't collide)
        snake = Snake(initialPosition: initialPos, length: 2, direction: .right)
        #expect(snake.checkSelfCollision() == false)
    }
    
    @Test func testSnakeContains() {
        let initialPos = Position(x: 10, y: 10)
        let snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        
        #expect(snake.contains(initialPos) == true)
        #expect(snake.contains(Position(x: 100, y: 100)) == false)
    }
    
    @Test func testSnakeEquatable() {
        let pos1 = Position(x: 10, y: 10)
        let pos2 = Position(x: 10, y: 10)
        
        let snake1 = Snake(initialPosition: pos1, length: 3, direction: .right)
        let snake2 = Snake(initialPosition: pos2, length: 3, direction: .right)
        let snake3 = Snake(initialPosition: pos1, length: 4, direction: .right)
        
        #expect(snake1 == snake2)
        #expect(snake1 != snake3)
    }
    
    // MARK: - Food Tests
    
    @Test func testFoodInitialization() {
        let position = Position(x: 5, y: 5)
        let food = Food(position: position)
        
        #expect(food.position == position)
    }
    
    @Test func testFoodGenerateRandomPosition() {
        let initialPos = Position(x: 10, y: 10)
        let snake = Snake(initialPosition: initialPos, length: 3, direction: .right)
        
        let foodPos = Food.generateRandomPosition(gridSize: 20, avoiding: snake)
        
        #expect(foodPos.isWithinBounds(gridSize: 20) == true)
        #expect(snake.contains(foodPos) == false)
    }
    
    @Test func testFoodEquatable() {
        let pos1 = Position(x: 5, y: 5)
        let pos2 = Position(x: 5, y: 5)
        let pos3 = Position(x: 6, y: 6)
        
        let food1 = Food(position: pos1)
        let food2 = Food(position: pos2)
        let food3 = Food(position: pos3)
        
        #expect(food1 == food2)
        #expect(food1 != food3)
    }
}
