import { network } from "hardhat";

const { viem } = await network.connect("sepolia");

const publicClient = await viem.getPublicClient();
const [walletClient] = await viem.getWalletClients();

const contract = await viem.deployContract("Vote");

console.log(contract);

console.log("Deployed at:", contract.address);

