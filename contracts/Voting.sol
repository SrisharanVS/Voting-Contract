pragma solidity ^0.8.28;
import { ByteHasher } from "@worldcoin/world-id-contracts/src/libraries/ByteHasher.sol";

using ByteHasher for bytes;
interface IWorldID {
    function verifyProof(
        uint256 root,
        uint256 groupId,
        uint256 signalHash,
        uint256 nullifierHash,
        uint256 externalNullifierHash,
        uint256[8] calldata proof
    ) external view;
}

contract VerifyLegacyV3 {
    IWorldID public immutable worldIdRouter;
    uint256 public constant GROUP_ID = 2; // Orb
    mapping(uint256 => bool) public nullifierHashes;
    uint256 internal immutable externalNullifierHash;
    enum VoteSide { NONE, YES, NO }
    mapping(uint256 => mapping(uint256 => VoteSide)) public votes;

    event VoteCast(
	    uint256 indexed marketId,
	    uint256 nullifierHash,
	    VoteSide voteSide
    );

    error InvalidNullifier();
    error AlreadyVoted();

    constructor(IWorldID _worldIdRouter) {
        worldIdRouter = _worldIdRouter;
    	externalNullifierHash = abi
        .encodePacked(abi.encodePacked("app_3cbd150e796e3901d440325ff29a5613").hashToField(), "verify-human")
        .hashToField();
    }
	

    function verifyLegacyAndExecute(
        uint256 root,
        uint256 nullifierHash,
        uint256[8] calldata proof,
    	VoteSide voteSide,
	uint256 marketId
    ) external {
        if (nullifierHashes[nullifierHash]) revert InvalidNullifier();
	if (votes[marketId][nullifierHash] != VoteSide.NONE) revert AlreadyVoted();
	
        worldIdRouter.verifyProof(
            root,
            GROUP_ID,
            abi.encodePacked("vote").hashToField(),
            nullifierHash,
            externalNullifierHash,
            proof
        );

        nullifierHashes[nullifierHash] = true;
	votes[marketId][nullifierHash] = voteSide;
    }
}
