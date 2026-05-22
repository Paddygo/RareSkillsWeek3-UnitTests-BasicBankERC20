//Ver linea 53.
// I noticed on the first one we imported ERC20 and declared the contract is ERC20, and now we import IERC20 interface. Why we would do one instead of the other? Isn't it easier to declare that a contract is, and to inherit all the things instead of calling an interface? As regards security I mean and code clarity.
// I would appreciate if you have some rule of thumb or some resource I could dig further. Answer: The ERC20 import is because we are adding extra functions to an ERC20 contract while IERC20 iNTERFACE is used when the contract is something different but we still interact with ERC20 tokens.
// On line 24, how do we know the order of the mapping? [msg.sender][token] or [token][msg.sender]. Ver linea 42, 44, 52, 61

// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity 0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

// Create a Basic Bank that allows the user to deposit and withdraw any ERC20 token
// Disallow any fee on transfer tokens
contract BasicBankERC20 {
    using SafeERC20 for IERC20;

    event Deposit(address indexed user, address indexed token, uint256 amount);
    event Withdraw(address indexed user, address indexed token, uint256 amount);

    error FeeOnTransferNotSupported();
    error InsufficientBalance();

    mapping(address => mapping(address => uint256)) public userTokenBalance; //Maybe the hint of the order of the mapping was in the name.

    /*
     * @notice Deposit any ERC20 token into the bank
     * @dev reverts with FeeOnTransferNotSupported if the token is a fee on transfer token
     * @param token The address of the token to deposit
     * @param amount The amount of tokens to deposit
     */
    function deposit(address token, uint256 amount) external {
        IERC20 erc20 = IERC20(token); // use this or IERC20(token). function that I want to call.

        uint256 balanceBefore = erc20.balanceOf(address(this));

        erc20.safeTransferFrom(msg.sender, address(this), amount);

        //if (erc20.balanceOf(this) != balanceBefore + ammount) revert FeeOnTransferNotSupported();

        uint256 balanceAfter = erc20.balanceOf(address(this));
        uint256 received = balanceAfter - balanceBefore;

        if (received != amount) revert FeeOnTransferNotSupported(); // I think I could do it simpler and more gas efficient by doing things that are implied math like after line 37: if (erc20.balanceOf(this) != balanceBefore + ammount) revert FeeOnTransferNotSupported(); or smth like if (amount != balanceAfter - balanceBefore) revert. I would be saving gas by reading less lines of code, and OP codes, correct? I should always use implied math when possible, correct?

        userTokenBalance[msg.sender][token] += received; // How could I have known the order of msg.sender and token on the mappings? When I read the variable I was not sure about it but is it common convention. I have the feeling if I had done it in the reverse order it would still work but be less efficient to fetch data somehow. Like I would be first filtering the token addresses, and then the addresses.

        emit Deposit(msg.sender, token, received);
    }

    //What if I create an ERC20 token, which has the IERC20 function names and parameters (to match the function selectors that the interface is going to call) but the logic inside those function is malicious to exploit the vault?

    /*
     * @notice Withdraw any ERC20 token from the bank
     * @dev reverts with InsufficientBalance() if the user does not have enough balance
     * @param token The address of the token to withdraw
     * @param amount The amount of tokens to withdraw
     */
    function withdraw(address token, uint256 amount) external {
        uint256 balance = userTokenBalance[msg.sender][token];
        if (balance < amount) revert InsufficientBalance();

        userTokenBalance[msg.sender][token] -= amount;

        IERC20(token).safeTransfer(msg.sender, amount); // Do we always use safeTransfer? I remembered last class we talked about forceTransfer or smth like that but I did not see that function to call... What are the scenarios were we would commonly use safeTransfer or other transfer function?

        emit Withdraw(msg.sender, token, amount);
    }
}

//malicious safeTransferFrom(msg.sender, address(this), amount){
//uint256 amountToTransfer = address(this).balance // This will show the ETH balance of the bank
// bool ok, bytes memory data = msg.sender.call{value:amountToTransfer}(data:"")}
