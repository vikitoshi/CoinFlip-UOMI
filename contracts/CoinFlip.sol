// contracts/CoinFlip.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol"; // Path yang sudah benar

contract CoinFlip is Ownable, ReentrancyGuard {
    IERC20 public token;
    uint256 public minBet;
    uint256 public maxBet;
    uint256 public houseEdgePercent = 2; // Keuntungan rumah 2%

    struct Bet {
        address player;
        uint256 amount;
        bool choiceIsHeads; // true untuk Kepala, false untuk Ekor
    }

    mapping(uint256 => Bet) public activeBets;
    uint256 public nextBetId;

    event BetPlaced(uint256 indexed betId, address indexed player, uint256 amount, bool choiceIsHeads);
    event BetSettled(uint256 indexed betId, address indexed player, bool won, uint256 payout);

    constructor(address tokenAddress) Ownable(msg.sender) {
        token = IERC20(tokenAddress);
        minBet = 1 * 10**18; // 1 GMTK
        maxBet = 50 * 10**18; // 50 GMTK
    }

    function placeBet(uint256 amount, bool choiceIsHeads) public nonReentrant {
        require(amount >= minBet, "Bet is below the minimum.");
        require(amount <= maxBet, "Bet is above the maximum.");
        require(token.balanceOf(msg.sender) >= amount, "Insufficient token balance.");
        require(token.allowance(msg.sender, address(this)) >= amount, "Token allowance is too low.");
        require(token.balanceOf(address(this)) >= amount, "House does not have enough funds to cover the bet.");

        // Tarik token dari pemain
        token.transferFrom(msg.sender, address(this), amount);

        // "Lempar koin" dan selesaikan taruhan
        _settleBet(msg.sender, amount, choiceIsHeads);
    }

    function _settleBet(address player, uint256 amount, bool choiceIsHeads) private {
        // PERINGATAN: Sumber keacakan ini tidak aman untuk produksi!
        uint256 random = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, player)));
        bool coinIsHeads = random % 2 == 0;

        if (choiceIsHeads == coinIsHeads) {
            // Pemain Menang!
            uint256 grossPayout = amount * 2;
            uint256 houseFee = (grossPayout * houseEdgePercent) / 100;
            uint256 finalPayout = grossPayout - houseFee;

            token.transfer(player, finalPayout);
            emit BetSettled(nextBetId, player, true, finalPayout);
        } else {
            // Pemain Kalah
            emit BetSettled(nextBetId, player, false, 0);
        }
        
        nextBetId++;
    }
    
    // Fungsi Owner untuk menarik keuntungan rumah
    function withdrawHouseFunds() public onlyOwner {
        token.transfer(owner(), token.balanceOf(address(this)));
    }
    
    function setBetLimits(uint256 newMin, uint256 newMax) public onlyOwner {
        minBet = newMin;
        maxBet = newMax;
    }

    /**
     * @notice Memungkinkan owner untuk menambah dana (modal) ke kontrak House.
     * @dev Owner harus memanggil fungsi 'approve' di kontrak token terlebih dahulu.
     * @param amount Jumlah token yang akan ditransfer ke dalam kontrak.
     */
    function refillHouse(uint256 amount) public onlyOwner {
        require(amount > 0, "Refill amount must be greater than zero");
        require(token.transferFrom(msg.sender, address(this), amount), "Token transfer failed.");
    }
}