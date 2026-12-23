// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AuditManagerV1} from "../../../privateHub/ParticipantStorage/modules/AuditManager/AuditManagerV1.sol";
import {RaylsAccessManagerV1} from "../../../privateHub/AccessControl/RaylsAccessManagerV1.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MockParticipantCore {
    function verifyParticipant(uint256) external pure returns (bool) { return true; }
    function verifyParticipants(uint256, uint256) external pure returns (bool) { return true; }
}

/// @notice Does AuditManagerV1.setAuditInfo check that the registered key material is
/// well-formed, or only that the caller is ParticipantStorage? This is a question about
/// what the contract itself guarantees, not about the real relayer/CTS, which were not run.
contract MyAuditKeyValidityTest is Test {
    AuditManagerV1 public auditManager;
    address public parentStorage;

    function setUp() public {
        address owner = makeAddr("owner");
        parentStorage = makeAddr("parentStorage");
        MockParticipantCore mockCore = new MockParticipantCore();
        RaylsAccessManagerV1 managerImpl = new RaylsAccessManagerV1();
        RaylsAccessManagerV1 manager = RaylsAccessManagerV1(address(new ERC1967Proxy(
            address(managerImpl), abi.encodeCall(RaylsAccessManagerV1.initialize, (owner))
        )));
        AuditManagerV1 impl = new AuditManagerV1();
        auditManager = AuditManagerV1(address(new ERC1967Proxy(
            address(impl), abi.encodeCall(AuditManagerV1.initialize, (address(mockCore), parentStorage, address(manager)))
        )));
    }

    function test_setAuditInfo_acceptsEmptyPublicKeyString() public {
        vm.prank(parentStorage);
        auditManager.setAuditInfo(1, "", hex"deadbeef", hex"00", 100);
        assertEq(auditManager.getAuditInfo(1).length, 1, "empty public key string was stored");
    }

    function test_setAuditInfo_acceptsEmptyCiphertextAndMac() public {
        vm.prank(parentStorage);
        auditManager.setAuditInfo(2, "0xAABBCC", "", "", 100);
        assertEq(auditManager.getAuditInfo(2).length, 1, "empty ciphertext and mac were stored");
    }

    function test_setAuditInfo_acceptsUnrelatedKeyAndCiphertext() public {
        // raylsViewPublicKey and encryptedRaylsViewPrivateKey are unrelated random bytes:
        // nothing on chain checks that the private key, once decrypted off-chain, actually
        // corresponds to this public key, or that it can decrypt anything at all.
        vm.prank(parentStorage);
        auditManager.setAuditInfo(3, "0xAABBCCDDEEFF00112233445566778899", hex"ffffffffffffffffffffffffffffffff", hex"0000", 100);
        assertEq(auditManager.getAuditInfo(3).length, 1, "unrelated key and ciphertext were stored");
    }

    function test_setAuditInfo_doesNotReplacePriorRecord() public {
        // Each call appends rather than replaces, so an attacker who could call this
        // function (blocked in this version by onlyParentStorage, per the AccessControl
        // test suite) could not use a bad registration to erase a good one either.
        vm.startPrank(parentStorage);
        auditManager.setAuditInfo(4, "0xGOOD", hex"01", hex"01", 100);
        auditManager.setAuditInfo(4, "0xBAD", hex"02", hex"02", 200);
        vm.stopPrank();
        assertEq(auditManager.getAuditInfo(4).length, 2, "both records kept");
    }
}
