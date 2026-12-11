// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";

/// Minimal view of the deployed ASIA token. The token itself is compiled with
/// solc 0.5.15 (see src/ASIACOIN.sol), so the tests deploy it from its artifact.
interface IAsia {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function decimals() external view returns (uint8);
    function totalSupply() external view returns (uint256);
    function balanceOf(address) external view returns (uint256);
    function allowance(address, address) external view returns (uint256);
    function transfer(address, uint256) external returns (bool);
    function approve(address, uint256) external returns (bool);
    function transferFrom(address, address, uint256) external returns (bool);
}

contract ASIACOINTest is Test {
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    uint256 constant SUPPLY = 100_000_000e18;
    IAsia token;
    address deployer = address(this);
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        token = IAsia(deployCode("ASIACOIN.sol:ASIACOIN"));
    }

    function test_Metadata() public view {
        assertEq(token.name(), "ASIA COIN");
        assertEq(token.symbol(), "ASIA");
        assertEq(token.decimals(), 18);
    }

    function test_FixedSupplyMintedToDeployer() public view {
        assertEq(token.totalSupply(), SUPPLY);
        assertEq(token.balanceOf(deployer), SUPPLY);
    }

    function test_NoMintOrOwnerFunctions() public {
        // The contract has no mint, burn, pause, owner or upgrade functions.
        // Calls to any such selector must revert.
        bytes4[6] memory selectors = [
            bytes4(keccak256("mint(address,uint256)")),
            bytes4(keccak256("burn(uint256)")),
            bytes4(keccak256("pause()")),
            bytes4(keccak256("owner()")),
            bytes4(keccak256("transferOwnership(address)")),
            bytes4(keccak256("upgradeTo(address)"))
        ];
        for (uint256 i; i < selectors.length; i++) {
            (bool ok,) = address(token).call(abi.encodeWithSelector(selectors[i], address(this), 1));
            assertFalse(ok);
        }
    }

    function test_Transfer() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit Transfer(deployer, alice, 1e18);
        assertTrue(token.transfer(alice, 1e18));
        assertEq(token.balanceOf(alice), 1e18);
        assertEq(token.balanceOf(deployer), SUPPLY - 1e18);
        assertEq(token.totalSupply(), SUPPLY);
    }

    function test_RevertWhen_TransferExceedsBalance() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1);
    }

    function test_ApproveAndTransferFrom() public {
        token.transfer(alice, 10e18);
        vm.prank(alice);
        vm.expectEmit(true, true, false, true, address(token));
        emit Approval(alice, bob, 4e18);
        token.approve(bob, 4e18);
        assertEq(token.allowance(alice, bob), 4e18);

        vm.prank(bob);
        assertTrue(token.transferFrom(alice, bob, 3e18));
        assertEq(token.balanceOf(bob), 3e18);
        assertEq(token.balanceOf(alice), 7e18);
        assertEq(token.allowance(alice, bob), 1e18);
    }

    function test_RevertWhen_TransferFromExceedsAllowance() public {
        token.transfer(alice, 10e18);
        vm.prank(alice);
        token.approve(bob, 1e18);
        vm.prank(bob);
        vm.expectRevert();
        token.transferFrom(alice, bob, 2e18);
    }

    function test_BurnIsTransferToDeadAddress() public {
        // ASIA has no burn function. Burns are transfers to an unspendable address,
        // which leave totalSupply() unchanged; circulating supply must subtract them.
        address dead = 0x000000000000000000000000000000000000dEaD;
        token.transfer(dead, 5e18);
        assertEq(token.balanceOf(dead), 5e18);
        assertEq(token.totalSupply(), SUPPLY);
    }

    function testFuzz_TransferConservesSupply(uint256 amount, address to) public {
        vm.assume(to != deployer);
        amount = bound(amount, 0, SUPPLY);
        token.transfer(to, amount);
        assertEq(token.balanceOf(to) + token.balanceOf(deployer), SUPPLY);
    }
}
